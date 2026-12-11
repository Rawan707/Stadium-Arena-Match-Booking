import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:stadium_shared/stadium_shared.dart';

class BookingService {
  final FirebaseFirestore _firestore;

  BookingService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<String> confirmBooking({
    required String userId,
    required String showId,
    required String slotId,
    required List<int> selectedSeats,
  }) async {
    // 1. Validate the customer.
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null || currentUser.uid != userId) {
      throw Exception('You must be logged in to book seats.');
    }

    // 2. Validate the selected seats.
    if (selectedSeats.isEmpty) {
      throw Exception('Please select at least one seat.');
    }

    if (selectedSeats.toSet().length != selectedSeats.length) {
      throw Exception('Duplicate seats are not allowed.');
    }

    if (selectedSeats.any((seat) => seat < 1 || seat > 47)) {
      throw Exception('Invalid seat selection.');
    }

    // 3. Prepare Firestore document references.
    final showRef = _firestore.collection('shows').doc(showId);

    final slotRef = showRef.collection('timeSlots').doc(slotId);

    final bookingRef = _firestore.collection('bookings').doc();

    final notificationRef =
        _firestore.collection('vendor_notifications').doc();

    // 4. Execute the transaction.
    return await _firestore.runTransaction<String>((transaction) async {
      // Read both documents before performing any writes.
      final showSnapshot = await transaction.get(showRef);
      final slotSnapshot = await transaction.get(slotRef);

      if (!showSnapshot.exists) {
        throw Exception('This show does not exist.');
      }

      if (!slotSnapshot.exists) {
        throw Exception('This time slot does not exist.');
      }

      final showData = showSnapshot.data()!;
      final slotData = slotSnapshot.data()!;

      if (showData['isActive'] != true ||
          slotData['isActive'] != true) {
        throw Exception('This show or time slot is no longer available.');
      }

      // 5. Get the latest booked seats from Firestore.
      final List<int> bookedSeats =
          List<int>.from(slotData['bookedSeats'] ?? []);

      // 6. Check whether another customer booked any selected seat.
      final alreadyBooked =
          selectedSeats.any((seat) => bookedSeats.contains(seat));

      if (alreadyBooked) {
        throw Exception(
          'Some selected seats have just been booked by another customer. '
          'Please select different seats.',
        );
      }

      final totalSeats = slotData['totalSeats'] ?? 47;

      if (bookedSeats.length + selectedSeats.length > totalSeats) {
        throw Exception('Not enough seats are available.');
      }

      // 7. Prepare the updated seats list.
      final updatedSeats = [...bookedSeats, ...selectedSeats];

      // 8. Create the booking record.
      final booking = BookingModel(
        id: bookingRef.id,
        userId: userId,
        showId: showId,
        slotId: slotId,
        selectedSeats: selectedSeats,
        seatCount: selectedSeats.length,
        bookingStatus: 'confirmed',
        createdAt: DateTime.now(),
      );

      // 9. Create a notification for the vendor.
      final notification = VendorNotificationModel(
        id: notificationRef.id,
        title: 'New Booking',
        message: '${selectedSeats.length} new seat(s) booked.',
        showId: showId,
        slotId: slotId,
        totalBookedSeats: updatedSeats.length,
        isRead: false,
        createdAt: DateTime.now(),
      );

      // 10. Save everything in the same transaction.
      transaction.update(slotRef, {
        'bookedSeats': updatedSeats,
      });

      transaction.set(bookingRef, booking.toMap());

      transaction.set(notificationRef, notification.toMap());

      return bookingRef.id;
    });
  }
}