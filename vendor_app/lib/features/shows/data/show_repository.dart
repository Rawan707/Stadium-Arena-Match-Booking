
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:stadium_shared/stadium_shared.dart';

class DashboardStats {
  const DashboardStats({
    required this.totalShows,
    required this.totalTimeSlots,
    required this.bookedSeats,
    required this.availableSeats,
  });

  final int totalShows;
  final int totalTimeSlots;
  final int bookedSeats;
  final int availableSeats;
}

class ShowRepository {
  ShowRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  // Load active shows from Firestore.
  Stream<List<ShowModel>> watchActiveShows() {
    return _firestore
        .collection('shows')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final shows = snapshot.docs
          .map((doc) => ShowModel.fromMap(doc.id, doc.data()))
          .toList();

      shows.sort((a, b) => a.showDate.compareTo(b.showDate));
      return shows;
    });
  }

  // Watch dashboard statistics in real time.
  Stream<DashboardStats> watchDashboardStats() {
    late StreamController<DashboardStats> controller;

    StreamSubscription<List<ShowModel>>? showsSubscription;

    final slotSubscriptions = <
        String,
        StreamSubscription<QuerySnapshot<Map<String, dynamic>>>
    >{};

    final slotsByShow = <String, List<TimeSlotModel>>{};

    var activeShowsCount = 0;

    void emitStats() {
      final slots = slotsByShow.values
          .expand((showSlots) => showSlots)
          .toList();

      final bookedSeats = slots.fold<int>(
        0,
        (total, slot) => total + slot.bookedSeats.length,
      );

      final availableSeats = slots.fold<int>(
        0,
        (total, slot) => total + slot.availableSeats,
      );

      if (!controller.isClosed) {
        controller.add(
          DashboardStats(
            totalShows: activeShowsCount,
            totalTimeSlots: slots.length,
            bookedSeats: bookedSeats,
            availableSeats: availableSeats,
          ),
        );
      }
    }

    controller = StreamController<DashboardStats>(
      onListen: () {
        showsSubscription = watchActiveShows().listen(
          (shows) {
            activeShowsCount = shows.length;

            final activeIds = shows.map((show) => show.id).toSet();

            final removedIds = slotSubscriptions.keys
                .where((id) => !activeIds.contains(id))
                .toList();

            for (final id in removedIds) {
              slotSubscriptions.remove(id)?.cancel();
              slotsByShow.remove(id);
            }

            for (final show in shows) {
              if (slotSubscriptions.containsKey(show.id)) continue;

              final subscription = _firestore
                  .collection('shows')
                  .doc(show.id)
                  .collection('timeSlots')
                  .snapshots()
                  .listen(
                (snapshot) {
                  slotsByShow[show.id] = snapshot.docs
                      .map(
                        (doc) => TimeSlotModel.fromMap(
                          doc.id,
                          doc.data(),
                        ),
                      )
                      .toList();

                  emitStats();
                },
                onError: (Object error, StackTrace stackTrace) {
                  if (!controller.isClosed) {
                    controller.addError(error, stackTrace);
                  }
                },
              );

              slotSubscriptions[show.id] = subscription;
            }

            emitStats();
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!controller.isClosed) {
              controller.addError(error, stackTrace);
            }
          },
        );
      },
      onCancel: () async {
        await showsSubscription?.cancel();

        for (final subscription in slotSubscriptions.values) {
          await subscription.cancel();
        }

        slotSubscriptions.clear();
        slotsByShow.clear();
      },
    );

    return controller.stream;
  }

  // Get the number of time slots for a show.
  Future<int> getTimeSlotsCount(String showId) async {
    final snapshot = await _firestore
        .collection('shows')
        .doc(showId)
        .collection('timeSlots')
        .get();

    return snapshot.docs.length;
  }

  // Get all time slots for a show.
  Future<List<TimeSlotModel>> getTimeSlots(String showId) async {
    final snapshot = await _firestore
        .collection('shows')
        .doc(showId)
        .collection('timeSlots')
        .get();

    final slots = snapshot.docs
        .map((doc) => TimeSlotModel.fromMap(doc.id, doc.data()))
        .toList();

    slots.sort((a, b) => a.startTime.compareTo(b.startTime));
    return slots;
  }

  // Watch booked seats in real time.
  Stream<Set<int>> watchBookedSeats(String showId, String slotId) {
    return _firestore
        .collection('shows')
        .doc(showId)
        .collection('timeSlots')
        .doc(slotId)
        .snapshots()
        .map((doc) {
      final data = doc.data();

      if (data == null) return <int>{};

      final rawSeats = data['bookedSeats'];

      if (rawSeats is! Iterable) return <int>{};

      return rawSeats
          .map((seat) {
            if (seat is int) return seat;
            if (seat is num) return seat.toInt();
            if (seat is String) return int.tryParse(seat);
            return null;
          })
          .whereType<int>()
          .toSet();
    });
  }

  // Create a new show with its time slots.
  Future<void> createShow({
    required String title,
    required String description,
    required DateTime showDate,
    required String imageUrl,
    String? localImagePath,
    required List<TimeSlotModel> timeSlots,
  }) async {
    _validateShowFields(
      title: title,
      description: description,
      imageUrl: imageUrl,
      localImagePath: localImagePath,
    );

    _validateTimeSlots(timeSlots);

    final today = DateUtilsHelper.dateOnly(DateTime.now());
    final selectedDate = DateUtilsHelper.dateOnly(showDate);

    if (selectedDate.isBefore(today)) {
      throw Exception('Show date cannot be in the past.');
    }

    final showRef = _firestore.collection('shows').doc();

    final show = ShowModel(
      id: showRef.id,
      title: title.trim(),
      description: description.trim(),
      imageUrl: imageUrl.trim(),
      localImagePath: localImagePath,
      showDate: showDate,
      createdAt: DateTime.now(),
      totalSeats: AppConstants.totalSeats,
    );

    final batch = _firestore.batch();

    batch.set(showRef, show.toMap());

    for (final slot in timeSlots) {
      final slotRef = showRef.collection('timeSlots').doc();
      final slotData = slot.toMap();

      slotData['totalSeats'] = AppConstants.totalSeats;
      slotData['bookedSeats'] = <int>[];
      slotData['isActive'] = true;

      batch.set(slotRef, slotData);
    }

    await batch.commit();
  }

  // Update an existing show and its time slots.
  Future<void> updateShow({
    required String showId,
    required String title,
    required String description,
    required DateTime showDate,
    required String imageUrl,
    String? localImagePath,
    required List<TimeSlotModel> timeSlots,
  }) async {
    _validateShowFields(
      title: title,
      description: description,
      imageUrl: imageUrl,
      localImagePath: localImagePath,
    );

    _validateTimeSlots(timeSlots);

    final showRef = _firestore.collection('shows').doc(showId);
    final showSnapshot = await showRef.get();

    if (!showSnapshot.exists) {
      throw Exception('Show not found.');
    }

    final oldShowData = showSnapshot.data()!;
    final slotsRef = showRef.collection('timeSlots');
    final oldSlotsSnapshot = await slotsRef.get();

    final oldSlots = <String, Map<String, dynamic>>{};

    var hasBookings = false;

    for (final doc in oldSlotsSnapshot.docs) {
      final data = doc.data();
      oldSlots[doc.id] = data;

      final bookedSeats = _readBookedSeats(data['bookedSeats']);

      if (bookedSeats.isNotEmpty) {
        hasBookings = true;
      }
    }

    final oldShowDate = _readDate(oldShowData['showDate']);
    final oldDateOnly = DateUtilsHelper.dateOnly(oldShowDate);
    final newDateOnly = DateUtilsHelper.dateOnly(showDate);

    if (hasBookings && oldDateOnly != newDateOnly) {
      throw Exception(
        'Show date cannot be changed because this show has existing bookings.',
      );
    }

    final newSlotIds = timeSlots
        .where((slot) => oldSlots.containsKey(slot.id))
        .map((slot) => slot.id)
        .toSet();

    // Do not allow deleting a slot that already has bookings.
    for (final entry in oldSlots.entries) {
      final slotId = entry.key;
      final slotData = entry.value;
      final bookedSeats = _readBookedSeats(slotData['bookedSeats']);

      if (!newSlotIds.contains(slotId) && bookedSeats.isNotEmpty) {
        throw Exception(
          'Cannot remove "${slotData['name'] ?? 'a time slot'}" '
          'because it already has bookings.',
        );
      }
    }

    final batch = _firestore.batch();

    batch.update(showRef, {
      'title': title.trim(),
      'description': description.trim(),
      'imageUrl': imageUrl.trim(),
      'localImagePath': localImagePath,
      'showDate': showDate,
      'updatedAt': DateTime.now(),
    });

    for (final slot in timeSlots) {
      final existingSlot = oldSlots[slot.id];

      if (existingSlot != null) {
        final bookedSeats = _readBookedSeats(
          existingSlot['bookedSeats'],
        );

        final oldStartTime =
            existingSlot['startTime']?.toString() ?? '';
        final oldEndTime =
            existingSlot['endTime']?.toString() ?? '';

        // A booked slot can be renamed, but its time cannot change.
        if (bookedSeats.isNotEmpty &&
            (slot.startTime != oldStartTime ||
                slot.endTime != oldEndTime)) {
          throw Exception(
            'The time of "${existingSlot['name'] ?? slot.name}" '
            'cannot be changed because it has bookings.',
          );
        }

        final slotRef = slotsRef.doc(slot.id);

        final updatedSlotData = <String, dynamic>{
          'name': slot.name.trim(),
          'startTime': slot.startTime,
          'endTime': slot.endTime,
        };

        // Preserve the existing booking data and seat configuration.
        if (bookedSeats.isEmpty) {
          updatedSlotData['isActive'] = slot.isActive;
        }

        batch.update(slotRef, updatedSlotData);
      } else {
        // This is a newly added slot.
        final newSlotRef = slotsRef.doc();
        final newSlotData = slot.toMap();

        newSlotData['name'] = slot.name.trim();
        newSlotData['totalSeats'] = AppConstants.totalSeats;
        newSlotData['bookedSeats'] = <int>[];
        newSlotData['isActive'] = true;

        batch.set(newSlotRef, newSlotData);
      }
    }

    // Remove old slots only when they have no bookings.
    for (final entry in oldSlots.entries) {
      final slotId = entry.key;

      if (!newSlotIds.contains(slotId)) {
        batch.delete(slotsRef.doc(slotId));
      }
    }

    await batch.commit();
  }

  // Delete a show and its time slots.
  Future<void> deleteShow(String showId) async {
    final showRef = _firestore.collection('shows').doc(showId);
    final slotsSnapshot = await showRef.collection('timeSlots').get();

    // Protect existing bookings from accidental deletion.
    for (final slot in slotsSnapshot.docs) {
      final bookedSeats = _readBookedSeats(
        slot.data()['bookedSeats'],
      );

      if (bookedSeats.isNotEmpty) {
        throw Exception(
          'Cannot delete this show because it has existing bookings.',
        );
      }
    }

    final batch = _firestore.batch();

    for (final slot in slotsSnapshot.docs) {
      batch.delete(slot.reference);
    }

    batch.delete(showRef);

    await batch.commit();
  }

  // Validate show information.
  void _validateShowFields({
    required String title,
    required String description,
    required String imageUrl,
    String? localImagePath,
  }) {
    if (title.trim().isEmpty) {
      throw Exception('Please enter the show title.');
    }

    if (description.trim().isEmpty) {
      throw Exception('Please enter the show description.');
    }

    if (imageUrl.trim().isEmpty &&
        (localImagePath == null || localImagePath.trim().isEmpty)) {
      throw Exception('Please select an image or enter an image URL.');
    }
  }

  // Validate slot count, names, times, and overlapping schedules.
  void _validateTimeSlots(List<TimeSlotModel> timeSlots) {
    if (timeSlots.isEmpty ||
        timeSlots.length > AppConstants.maxTimeSlots) {
      throw Exception(
        'A show must have between 1 and '
        '${AppConstants.maxTimeSlots} time slots.',
      );
    }

    final ranges = <({int start, int end, String name})>[];

    for (final slot in timeSlots) {
      if (slot.name.trim().isEmpty) {
        throw Exception('Please enter a name for every time slot.');
      }

      final start = _timeToMinutes(slot.startTime);
      final end = _timeToMinutes(slot.endTime);

      if (start == null || end == null) {
        throw Exception(
          'Please enter valid times using the HH:mm format.',
        );
      }

      if (end <= start) {
        throw Exception(
          'End time must be after start time for "${slot.name}".',
        );
      }

      ranges.add((
        start: start,
        end: end,
        name: slot.name,
      ));
    }

    ranges.sort((a, b) => a.start.compareTo(b.start));

    for (var i = 0; i < ranges.length - 1; i++) {
      if (ranges[i].end > ranges[i + 1].start) {
        throw Exception(
          '"${ranges[i].name}" overlaps with '
          '"${ranges[i + 1].name}".',
        );
      }
    }
  }

  int? _timeToMinutes(String value) {
    final match = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$')
        .firstMatch(value);

    if (match == null) return null;

    final hours = int.parse(match.group(1)!);
    final minutes = int.parse(match.group(2)!);

    return hours * 60 + minutes;
  }

  List<int> _readBookedSeats(dynamic rawSeats) {
    if (rawSeats is! Iterable) return <int>[];

    return rawSeats
        .map((seat) {
          if (seat is int) return seat;
          if (seat is num) return seat.toInt();
          if (seat is String) return int.tryParse(seat);
          return null;
        })
        .whereType<int>()
        .toSet()
        .toList();
  }

  DateTime _readDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;

    throw Exception('Invalid show date in Firestore.');
  }
}

// Helper to compare dates without considering the time.
class DateUtilsHelper {
  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
