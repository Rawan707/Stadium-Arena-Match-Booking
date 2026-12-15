
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:stadium_shared/stadium_shared.dart';

import '../logic/show_cubit.dart';

class AddShowScreen extends StatefulWidget {
  const AddShowScreen({
    super.key,
    this.show,
  });

  final ShowModel? show;

  bool get isEditing => show != null;

  @override
  State<AddShowScreen> createState() => _AddShowScreenState();
}

class _AddShowScreenState extends State<AddShowScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  final List<_SlotFormData> _slots = [];

  DateTime? _selectedDate;
  XFile? _selectedImage;
  bool _isLoadingExistingData = false;
  bool _hasExistingBookings = false;

  @override
  void initState() {
    super.initState();

    if (widget.isEditing) {
      _loadExistingShow();
    } else {
      _slots.add(_SlotFormData());
    }
  }

  Future<void> _loadExistingShow() async {
    final show = widget.show!;

    _titleController.text = show.title;
    _descriptionController.text = show.description;
    _imageUrlController.text = show.imageUrl;
    _selectedDate = show.showDate;

    _isLoadingExistingData = true;

    try {
      final slots = await context
          .read<ShowCubit>()
          .getTimeSlots(show.id);

      if (!mounted) return;

      for (final slot in slots) {
        _slots.add(
          _SlotFormData(
            id: slot.id,
            name: slot.name,
            startTime: slot.startTime,
            endTime: slot.endTime,
            bookedSeats: slot.bookedSeats,
            isActive: slot.isActive,
            totalSeats: slot.totalSeats,
          ),
        );

        if (slot.bookedSeats.isNotEmpty) {
          _hasExistingBookings = true;
        }
      }

      if (_slots.isEmpty) {
        _slots.add(_SlotFormData());
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load time slots: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingExistingData = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();

    for (final slot in _slots) {
      slot.dispose();
    }

    super.dispose();
  }

  // Date selection.
  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today,
      firstDate: today,
      lastDate: DateTime.now().add(
        const Duration(days: 3650),
      ),
    );

    if (pickedDate == null || !mounted) return;

    setState(() {
      _selectedDate = pickedDate;
    });
  }

  // Convert HH:mm into minutes.
  int? _timeToMinutes(String value) {
    final match = RegExp(
      r'^([01]\d|2[0-3]):([0-5]\d)$',
    ).firstMatch(value);

    if (match == null) return null;

    return int.parse(match.group(1)!) * 60 +
        int.parse(match.group(2)!);
  }

  // Format TimeOfDay as HH:mm.
  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  // Select a time for a slot.
  Future<void> _pickTime(
    _SlotFormData slot,
    bool isStartTime,
  ) async {
    if (slot.bookedSeats.isNotEmpty) return;

    final currentValue = isStartTime
        ? slot.startTimeController.text
        : slot.endTimeController.text;

    final parts = currentValue.split(':');

    final initialTime = parts.length == 2
        ? TimeOfDay(
            hour: int.tryParse(parts[0]) ?? 10,
            minute: int.tryParse(parts[1]) ?? 0,
          )
        : TimeOfDay.now();

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (pickedTime == null || !mounted) return;

    setState(() {
      final value = _formatTime(pickedTime);

      if (isStartTime) {
        slot.startTimeController.text = value;
      } else {
        slot.endTimeController.text = value;
      }
    });
  }

  // Add a new slot.
  void _addSlot() {
    if (_slots.length >= AppConstants.maxTimeSlots) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Maximum ${AppConstants.maxTimeSlots} time slots allowed.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _slots.add(_SlotFormData());
    });
  }

  // Remove a slot only when it has no bookings.
  void _removeSlot(int index) {
    final slot = _slots[index];

    if (slot.bookedSeats.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cannot remove a time slot that has bookings.',
          ),
        ),
      );
      return;
    }

    if (_slots.length == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('At least one time slot is required.'),
        ),
      );
      return;
    }

    setState(() {
      _slots.removeAt(index);
      slot.dispose();
    });
  }

  // Camera and Gallery are for local preview only.
  // The image URL is the value saved in Firestore and shown in Customer App.
  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (pickedFile == null || !mounted) return;

      setState(() {
        _selectedImage = pickedFile;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to select image: $error'),
        ),
      );
    }
  }

  Future<void> _showImageSourceDialog() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take a photo'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from gallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Firestore stores a String URL, not a local device image.
  String? _validateImage() {
    final value = _imageUrlController.text.trim();

    if (value.isEmpty) {
      return 'Please enter an image URL. Camera and Gallery images are preview only.';
    }

    final uri = Uri.tryParse(value);

    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return 'Please enter a valid HTTP or HTTPS image URL.';
    }

    return null;
  }

  // Validate slot times and overlapping schedules.
  String? _validateSlots() {
    if (_slots.isEmpty ||
        _slots.length > AppConstants.maxTimeSlots) {
      return 'A show must have between 1 and '
          '${AppConstants.maxTimeSlots} time slots.';
    }

    final ranges = <({int start, int end, String name})>[];

    for (var i = 0; i < _slots.length; i++) {
      final slot = _slots[i];

      final name = slot.nameController.text.trim();
      final startText = slot.startTimeController.text.trim();
      final endText = slot.endTimeController.text.trim();

      if (name.isEmpty) {
        return 'Please enter a name for slot ${i + 1}.';
      }

      final start = _timeToMinutes(startText);
      final end = _timeToMinutes(endText);

      if (start == null || end == null) {
        return 'Please select valid start and end times for "$name".';
      }

      if (end <= start) {
        return 'End time must be after start time for "$name".';
      }

      ranges.add((
        start: start,
        end: end,
        name: name,
      ));
    }

    ranges.sort((a, b) => a.start.compareTo(b.start));

    for (var i = 0; i < ranges.length - 1; i++) {
      if (ranges[i].end > ranges[i + 1].start) {
        return '"${ranges[i].name}" overlaps with '
            '"${ranges[i + 1].name}".';
      }
    }

    return null;
  }

  // Build TimeSlotModel objects while preserving existing IDs and bookings.
  List<TimeSlotModel> _buildTimeSlots() {
    return _slots.map((slot) {
      return TimeSlotModel(
        id: slot.id,
        name: slot.nameController.text.trim(),
        startTime: slot.startTimeController.text.trim(),
        endTime: slot.endTimeController.text.trim(),
        isActive: slot.isActive,
        totalSeats: slot.totalSeats,
        bookedSeats: slot.bookedSeats,
      );
    }).toList();
  }

  // Save a new show or update an existing one.
  Future<void> _saveShow() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a show date.'),
        ),
      );
      return;
    }

    final imageError = _validateImage();

    if (imageError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(imageError)),
      );
      return;
    }

    final slotError = _validateSlots();

    if (slotError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(slotError)),
      );
      return;
    }

    final imageUrl = _imageUrlController.text.trim();

    final cubit = context.read<ShowCubit>();

    bool success;

    if (widget.isEditing) {
      success = await cubit.updateShow(
        showId: widget.show!.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        showDate: _selectedDate!,
        imageUrl: imageUrl,
        localImagePath: null,
        timeSlots: _buildTimeSlots(),
      );
    } else {
      success = await cubit.createShow(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        showDate: _selectedDate!,
        imageUrl: imageUrl,
        timeSlots: _buildTimeSlots(),
      );
    }

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      final message = cubit.state.errorMessage ??
          'Something went wrong. Please try again.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  // Image preview.
  Widget _buildImagePreview() {
    if (_selectedImage != null) {
      return FutureBuilder<Uint8List>(
        future: _selectedImage!.readAsBytes(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return Image.memory(
              snapshot.data!,
              height: 190,
              width: double.infinity,
              fit: BoxFit.cover,
            );
          }

          if (snapshot.hasError) {
            return _imagePlaceholder();
          }

          return const SizedBox(
            height: 190,
            child: Center(child: CircularProgressIndicator()),
          );
        },
      );
    }

    final url = _imageUrlController.text.trim();

    if (url.isNotEmpty) {
      return Image.network(
        url,
        height: 190,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imagePlaceholder(),
      );
    }

    final localPath = widget.show?.localImagePath;

    if (!kIsWeb && localPath != null && localPath.isNotEmpty) {
      return Image.file(
        File(localPath),
        height: 190,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imagePlaceholder(),
      );
    }

    return _imagePlaceholder();
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 190,
      width: double.infinity,
      color: Colors.grey.shade100,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_outlined,
            size: 48,
            color: Colors.grey,
          ),
          SizedBox(height: 8),
          Text(
            'No image selected',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInformationSection() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(
              'Show Information',
              'Enter the basic details of your event.',
              Icons.event_note_outlined,
            ),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Show Title',
                hintText: 'Enter show title',
                prefixIcon: Icon(Icons.title),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Show title is required.';
                }

                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Enter show description',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.description_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Description is required.';
                }

                return null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _hasExistingBookings ? null : _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Show Date',
                  prefixIcon: const Icon(Icons.calendar_month),
                  suffixIcon: const Icon(Icons.date_range),
                  border: const OutlineInputBorder(),
                  helperText: _hasExistingBookings
                      ? 'Date cannot be changed because bookings exist.'
                      : 'Select the event date.',
                ),
                child: Text(
                  _selectedDate == null
                      ? 'Select date'
                      : '${_selectedDate!.day.toString().padLeft(2, '0')}/'
                          '${_selectedDate!.month.toString().padLeft(2, '0')}/'
                          '${_selectedDate!.year}',
                  style: TextStyle(
                    color: _selectedDate == null
                        ? Colors.grey
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(
              'Show Image',
              'Camera and Gallery preview images. Enter a URL to save it for customers.',
              Icons.image_outlined,
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _buildImagePreview(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _showImageSourceDialog,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Choose Image'),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _imageUrlController,
              keyboardType: TextInputType.url,
              onChanged: (_) {
                setState(() {
                  if (_imageUrlController.text.trim().isNotEmpty) {
                    _selectedImage = null;
                  }
                });
              },
              decoration: const InputDecoration(
                labelText: 'Image URL',
                hintText: 'https://example.com/image.jpg',
                prefixIcon: Icon(Icons.link),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Camera and Gallery are for preview only. Enter a publicly accessible image URL to save it in Firestore and display it in Customer App.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlotCard(int index) {
    final slot = _slots[index];
    final hasBookings = slot.bookedSeats.isNotEmpty;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Time Slot ${index + 1}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                if (hasBookings)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${slot.bookedSeats.length} booked',
                      style: TextStyle(
                        color: Colors.orange.shade800,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                IconButton(
                  tooltip: hasBookings
                      ? 'Cannot remove a booked slot'
                      : 'Remove slot',
                  onPressed: hasBookings || _slots.length == 1
                      ? null
                      : () => _removeSlot(index),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            TextFormField(
              controller: slot.nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Slot Name',
                hintText: 'e.g. Morning Session',
                prefixIcon: Icon(Icons.label_outline),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Slot name is required.';
                }

                return null;
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: hasBookings
                        ? null
                        : () => _pickTime(slot, true),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Start Time',
                        prefixIcon: const Icon(Icons.access_time),
                        border: const OutlineInputBorder(),
                        enabled: !hasBookings,
                      ),
                      child: Text(
                        slot.startTimeController.text.isEmpty
                            ? 'Select time'
                            : slot.startTimeController.text,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: hasBookings
                        ? null
                        : () => _pickTime(slot, false),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'End Time',
                        prefixIcon: const Icon(Icons.access_time_filled),
                        border: const OutlineInputBorder(),
                        enabled: !hasBookings,
                      ),
                      child: Text(
                        slot.endTimeController.text.isEmpty
                            ? 'Select time'
                            : slot.endTimeController.text,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (hasBookings) ...[
              const SizedBox(height: 10),
              Text(
                'This slot has bookings. You can rename it, but its time cannot be changed or the slot removed.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.orange.shade800,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.event_seat_outlined,
                  size: 17,
                  color: Colors.grey,
                ),
                const SizedBox(width: 6),
                Text(
                  '${slot.bookedSeats.length} booked seats',
                  style: const TextStyle(fontSize: 12),
                ),
                const Spacer(),
                Text(
                  '${slot.totalSeats} total seats',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSlotsSection() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(
              'Time Slots',
              'Add between 1 and ${AppConstants.maxTimeSlots} sessions.',
              Icons.schedule_outlined,
            ),
            ...List.generate(
              _slots.length,
              _buildSlotCard,
            ),
            if (_slots.length < AppConstants.maxTimeSlots)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _addSlot,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Time Slot'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.isEditing;

    return BlocListener<ShowCubit, ShowState>(
      listenWhen: (previous, current) =>
          previous.successMessage != current.successMessage &&
          current.successMessage != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.successMessage!)),
        );
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isEditing ? 'Edit Show' : 'Add New Show',
          ),
        ),
        body: _isLoadingExistingData
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.75),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              isEditing
                                  ? Icons.edit_calendar_outlined
                                  : Icons.add_circle_outline,
                              color: Colors.white,
                              size: 32,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              isEditing
                                  ? 'Update Your Event'
                                  : 'Create a New Event',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              isEditing
                                  ? 'Update show information and sessions.'
                                  : 'Fill in the details to create your show.',
                              style: const TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildInformationSection(),
                      const SizedBox(height: 16),
                      _buildImageSection(),
                      const SizedBox(height: 16),
                      _buildTimeSlotsSection(),
                      const SizedBox(height: 24),
                      BlocBuilder<ShowCubit, ShowState>(
                        builder: (context, state) {
                          return SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton.icon(
                              onPressed: state.isSaving
                                  ? null
                                  : _saveShow,
                              icon: state.isSaving
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Icon(
                                      isEditing
                                          ? Icons.save_outlined
                                          : Icons.add_circle_outline,
                                    ),
                              label: Text(
                                state.isSaving
                                    ? 'Please wait...'
                                    : isEditing
                                        ? 'Save Changes'
                                        : 'Save Show',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _SlotFormData {
  _SlotFormData({
    String id = '',
    String name = '',
    String startTime = '',
    String endTime = '',
    this.bookedSeats = const [],
    this.isActive = true,
    this.totalSeats = AppConstants.totalSeats,
  }) {
    this.id = id;
    nameController.text = name;
    startTimeController.text = startTime;
    endTimeController.text = endTime;
  }

  late final String id;

  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController startTimeController =
      TextEditingController();

  final TextEditingController endTimeController =
      TextEditingController();

  final List<int> bookedSeats;
  final bool isActive;
  final int totalSeats;

  void dispose() {
    nameController.dispose();
    startTimeController.dispose();
    endTimeController.dispose();
  }
}
