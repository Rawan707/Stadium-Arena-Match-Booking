import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:stadium_shared/stadium_shared.dart';

class ShowService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _slots(String showId) =>
      _db.collection('shows').doc(showId).collection('timeSlots');

  Stream<List<TimeSlotModel>> watchActiveSlots(String showId) {
    return _slots(showId).snapshots().map((snapshot) => snapshot.docs
        .map((d) => TimeSlotModel.fromMap(d.id, d.data()))
        .where((s) => s.isActive)
        .toList());
  }

  Stream<Set<int>> watchBookedSeats(String showId, String slotId) {
    return _slots(showId).doc(slotId).snapshots().map(
        (doc) => List<int>.from(doc.data()?['bookedSeats'] ?? []).toSet());
  }
}