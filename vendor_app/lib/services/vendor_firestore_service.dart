import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:stadium_shared/stadium_shared.dart';

class VendorFirestoreService {
  final _db = FirebaseFirestore.instance;

  static const slotsCollection = 'timeSlots';

  Stream<List<ShowModel>> shows() => _db
      .collection('shows')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) =>
          s.docs.map((d) => ShowModel.fromMap(d.id, d.data())).toList());

  Stream<List<TimeSlotModel>> slots(String showId) => _db
      .collection('shows')
      .doc(showId)
      .collection(slotsCollection)
      .snapshots()
      .map((s) =>
          s.docs.map((d) => TimeSlotModel.fromMap(d.id, d.data())).toList());

  Stream<Set<int>> bookedSeats(String showId, String slotId) => _db
      .collection('bookings')
      .where('showId', isEqualTo: showId)
      .where('slotId', isEqualTo: slotId)
      .snapshots()
      .map((s) {
        final seats = <int>{};
        for (final d in s.docs) {
          final b = BookingModel.fromMap(d.id, d.data());
          if (b.bookingStatus == 'confirmed') seats.addAll(b.selectedSeats);
        }
        return seats;
      });

  // ---------- Notifications ----------

  Stream<List<VendorNotificationModel>> notifications() => _db
      .collection('vendor_notifications')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs
          .map((d) => VendorNotificationModel.fromMap(d.id, d.data()))
          .toList());

  Stream<int> unreadCount() => _db
      .collection('vendor_notifications')
      .where('isRead', isEqualTo: false)
      .snapshots()
      .map((s) => s.docs.length);

  Future<void> markRead(String id) =>
      _db.collection('vendor_notifications').doc(id).update({'isRead': true});

  Future<void> markAllRead() async {
    final unread = await _db
        .collection('vendor_notifications')
        .where('isRead', isEqualTo: false)
        .get();
    final batch = _db.batch();
    for (final d in unread.docs) {
      batch.update(d.reference, {'isRead': true});
    }
    await batch.commit();
  }

  Future<ShowModel?> getShow(String showId) async {
    final d = await _db.collection('shows').doc(showId).get();
    return d.exists ? ShowModel.fromMap(d.id, d.data()!) : null;
  }

  Future<TimeSlotModel?> getSlot(String showId, String slotId) async {
    final d = await _db
        .collection('shows')
        .doc(showId)
        .collection(slotsCollection)
        .doc(slotId)
        .get();
    return d.exists ? TimeSlotModel.fromMap(d.id, d.data()!) : null;
  }
}