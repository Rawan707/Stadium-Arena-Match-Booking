class BookingModel {
  final String id;
  final String userId;
  final String showId;
  final String slotId;
  final List<int> selectedSeats;
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.userId,
    required this.showId,
    required this.slotId,
    required this.selectedSeats,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'showId': showId,
      'slotId': slotId,
      'selectedSeats': selectedSeats,
      'createdAt': createdAt,
    };
  }

  factory BookingModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return BookingModel(
      id: id,
      userId: map['userId'],
      showId: map['showId'],
      slotId: map['slotId'],
      selectedSeats: List<int>.from(map['selectedSeats'] ?? []),
      createdAt: (map['createdAt'] as dynamic).toDate(),
    );
  }
}