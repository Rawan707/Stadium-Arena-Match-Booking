import '../constants/app_constants.dart';

class ShowModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final DateTime showDate;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isActive;
  final int totalSeats;

  ShowModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.showDate,
    required this.createdAt,
    this.updatedAt,
    this.isActive = true,
    this.totalSeats = AppConstants.totalSeats,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'showDate': showDate,      // Firestore converts DateTime to Timestamp
      'createdAt': createdAt,
      'updatedAt': updatedAt ?? DateTime.now(),
      'isActive': isActive,
      'totalSeats': totalSeats,
    };
  }

  factory ShowModel.fromMap(String id, Map<String, dynamic> map) {
    return ShowModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      showDate: (map['showDate'] as dynamic).toDate(),
      createdAt: (map['createdAt'] as dynamic).toDate(),
      updatedAt: map['updatedAt'] == null
          ? null
          : (map['updatedAt'] as dynamic).toDate(),
      isActive: map['isActive'] ?? true,
      totalSeats: map['totalSeats'] ?? AppConstants.totalSeats,
    );
  }
}