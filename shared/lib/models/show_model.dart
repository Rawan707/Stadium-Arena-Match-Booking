
import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/app_constants.dart';

class ShowModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String? localImagePath;
  final DateTime showDate;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isActive;
  final int totalSeats;

  ShowModel({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl = '',
    this.localImagePath,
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
      'localImagePath': localImagePath,
      'showDate': showDate,
      'createdAt': createdAt,
      'updatedAt': updatedAt ?? DateTime.now(),
      'isActive': isActive,
      'totalSeats': totalSeats,
    };
  }

  factory ShowModel.fromMap(String id, Map<String, dynamic> map) {
    return ShowModel(
      id: id,
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      imageUrl: map['imageUrl']?.toString() ?? '',
      localImagePath: map['localImagePath']?.toString(),
      showDate: _readDate(map['showDate']),
      createdAt: _readDate(map['createdAt']),
      updatedAt: map['updatedAt'] == null
          ? null
          : _readDate(map['updatedAt']),
      isActive: map['isActive'] as bool? ?? true,
      totalSeats: (map['totalSeats'] as num?)?.toInt() ??
          AppConstants.totalSeats,
    );
  }

  static DateTime _readDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;

    throw FormatException(
      'Invalid or missing date in Show document. Value: $value',
    );
  }
}
