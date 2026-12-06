class BookingModel {
  final String id;
  final String userId;
  final String showId;
  final String slotId;
  final List<int> selectedSeats;
  final int seatCount;
  final String bookingStatus; // "confirmed"
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.userId,
    required this.showId,
    required this.slotId,
    required this.selectedSeats,
    int? seatCount,
    this.bookingStatus = 'confirmed',
    required this.createdAt,
  }) : seatCount = seatCount ?? selectedSeats.length;

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'showId': showId,
      'slotId': slotId,
      'selectedSeats': selectedSeats,
      'seatCount': seatCount,
      'bookingStatus': bookingStatus,
      'createdAt': createdAt,
    };
  }

  factory BookingModel.fromMap(String id, Map<String, dynamic> map) {
    final seats = List<int>.from(map['selectedSeats'] ?? []);
    return BookingModel(
      id: id,
      userId: map['userId'] ?? '',
      showId: map['showId'] ?? '',
      slotId: map['slotId'] ?? '',
      selectedSeats: seats,
      seatCount: map['seatCount'] ?? seats.length,
      bookingStatus: map['bookingStatus'] ?? 'confirmed',
      createdAt: (map['createdAt'] as dynamic).toDate(),
    );
  }
}