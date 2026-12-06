import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:stadium_shared/stadium_shared.dart';

class SeatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _slots(String showId) =>
      _db.collection('shows').doc(showId).collection('timeSlots');

  /// All active time slots of a show (live, so "X seats available" stays current).
  Stream<List<TimeSlotModel>> streamTimeSlots(String showId) {
    return _slots(showId).snapshots().map(
          (snap) => snap.docs
              .map((doc) => TimeSlotModel.fromMap(doc.id, doc.data()))
              .where((s) => s.isActive)
              .toList(),
        );
  }

  /// Booked seats of ONE session. This is the real-time part.
  Stream<Set<int>> streamBookedSeats(String showId, String slotId) {
    return _slots(showId).doc(slotId).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return <int>{};
      return List<int>.from(data['bookedSeats'] ?? []).toSet();
    });
  }
}