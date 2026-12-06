class VendorNotificationModel {
  final String id;
  final String title;
  final String message;
  final String showId;
  final String slotId;
  final int totalBookedSeats; // total booked in that slot after this booking
  final bool isRead;
  final DateTime createdAt;

  VendorNotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.showId,
    required this.slotId,
    required this.totalBookedSeats,
    this.isRead = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'message': message,
      'showId': showId,
      'slotId': slotId,
      'totalBookedSeats': totalBookedSeats,
      'isRead': isRead,
      'createdAt': createdAt,
    };
  }

  factory VendorNotificationModel.fromMap(String id, Map<String, dynamic> map) {
    return VendorNotificationModel(
      id: id,
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      showId: map['showId'] ?? '',
      slotId: map['slotId'] ?? '',
      totalBookedSeats: map['totalBookedSeats'] ?? 0,
      isRead: map['isRead'] ?? false,
      createdAt: (map['createdAt'] as dynamic).toDate(),
    );
  }
}