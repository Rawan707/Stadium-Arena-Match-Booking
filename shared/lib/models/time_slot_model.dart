class TimeSlotModel {
  final String id;
  final String time;
  final List<int> bookedSeats;

  TimeSlotModel({
    required this.id,
    required this.time,
    this.bookedSeats = const [],
  });

  int get availableSeats => 47 - bookedSeats.length;

  Map<String, dynamic> toMap() {
    return {
      'time': time,
      'bookedSeats': bookedSeats,
    };
  }

  factory TimeSlotModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return TimeSlotModel(
      id: id,
      time: map['time'],
      bookedSeats: List<int>.from(map['bookedSeats'] ?? []),
    );
  }
}