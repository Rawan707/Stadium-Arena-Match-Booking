
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stadium_shared/stadium_shared.dart';

import '../logic/show_cubit.dart';
import 'add_show_screen.dart';
import 'slot_details_screen.dart';

class ShowDetailsScreen extends StatefulWidget {
  const ShowDetailsScreen({
    super.key,
    required this.show,
  });

  final ShowModel show;

  @override
  State<ShowDetailsScreen> createState() =>
      _ShowDetailsScreenState();
}

class _ShowDetailsScreenState extends State<ShowDetailsScreen> {
  late ShowModel _show;
  late Future<List<TimeSlotModel>> _slotsFuture;

  @override
  void initState() {
    super.initState();
    _show = widget.show;
    _loadTimeSlots();
  }

  void _loadTimeSlots() {
    _slotsFuture = context.read<ShowCubit>().getTimeSlots(_show.id);
  }

  Future<void> _refreshDetails() async {
    setState(() {
      _loadTimeSlots();
    });
  }

  Future<void> _editShow() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddShowScreen(show: _show),
      ),
    );

    if (!mounted || updated != true) return;

    final freshShow = context
        .read<ShowCubit>()
        .state
        .shows
        .where((item) => item.id == _show.id)
        .firstOrNull;

    setState(() {
      if (freshShow != null) {
        _show = freshShow;
      }

      _loadTimeSlots();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Show updated successfully.'),
      ),
    );
  }

  Widget _buildShowImage() {
    if (_show.imageUrl.trim().isNotEmpty) {
      return Image.network(
        _show.imageUrl,
        width: double.infinity,
        height: 230,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _imagePlaceholder(),
      );
    }

    final path = _show.localImagePath;

    if (!kIsWeb && path != null && path.trim().isNotEmpty) {
      return Image.file(
        File(path),
        width: double.infinity,
        height: 230,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _imagePlaceholder(),
      );
    }

    return _imagePlaceholder();
  }

  Widget _imagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 230,
      color: Colors.grey.shade200,
      child: const Icon(
        Icons.image_outlined,
        size: 60,
        color: Colors.grey,
      ),
    );
  }

  void _openSlotDetails(TimeSlotModel slot) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SlotDetailsScreen(
          showId: _show.id,
          slot: slot,
        ),
      ),
    );
  }

  Widget _buildTimeSlotCard(TimeSlotModel slot) {
    final totalSeats = slot.totalSeats;
    final bookedSeats = slot.bookedSeats.length;
    final availableSeats = slot.availableSeats;

    final progress = totalSeats <= 0
        ? 0.0
        : (bookedSeats / totalSeats)
            .clamp(0.0, 1.0)
            .toDouble();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openSlotDetails(slot),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      slot.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: slot.isActive
                          ? Colors.green.shade100
                          : Colors.red.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      slot.isActive ? 'Active' : 'Inactive',
                      style: TextStyle(
                        color: slot.isActive
                            ? Colors.green.shade800
                            : Colors.red.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    color: Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.access_time, size: 16),
                  const SizedBox(width: 6),
                  Text(slot.time),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Booked: $bookedSeats'),
                  Text('Available: $availableSeats'),
                  Text('Total: $totalSeats'),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Tap to view seat layout',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Show Details'),
        actions: [
          IconButton(
            tooltip: 'Edit Show',
            onPressed: _editShow,
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshDetails,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _buildShowImage(),
              ),
              const SizedBox(height: 20),
              Text(
                _show.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(_show.description),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    '${_show.showDate.day}/'
                    '${_show.showDate.month}/'
                    '${_show.showDate.year}',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Time Slots',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              FutureBuilder<List<TimeSlotModel>>(
                future: _slotsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        children: [
                          Text(
                            'Failed to load time slots: ${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _refreshDetails,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  final slots = snapshot.data ?? [];

                  if (slots.isEmpty) {
                    return const Text('No time slots found.');
                  }

                  return Column(
                    children: slots
                        .map(_buildTimeSlotCard)
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
