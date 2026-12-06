import '../constants/app_constants.dart';

class TimeSlotModel {
  final String id;
  final String name;        // "Evening session"
  final String startTime;   // "19:00"
  final String endTime;     // "21:00"
  final bool isActive;
  final int totalSeats;
  final List<int> bookedSeats;

  TimeSlotModel({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    this.isActive = true,
    this.totalSeats = AppConstants.totalSeats,
    this.bookedSeats = const [],
  });

  String get time => '$startTime - $endTime';
  int get availableSeats => totalSeats - bookedSeats.length;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'startTime': startTime,
      'endTime': endTime,
      'isActive': isActive,
      'totalSeats': totalSeats,
      'bookedSeats': bookedSeats,
    };
  }

  factory TimeSlotModel.fromMap(String id, Map<String, dynamic> map) {
    return TimeSlotModel(
      id: id,
      name: map['name'] ?? '',
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
      isActive: map['isActive'] ?? true,
      totalSeats: map['totalSeats'] ?? AppConstants.totalSeats,
      bookedSeats: List<int>.from(map['bookedSeats'] ?? []),
    );
  }
}