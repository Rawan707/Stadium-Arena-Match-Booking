import 'package:stadium_shared/stadium_shared.dart';

class TimeSlotState {
  final bool isLoading;
  final List<TimeSlotModel> slots;
  final String? errorMessage;

  const TimeSlotState({
    this.isLoading = false,
    this.slots = const [],
    this.errorMessage,
  });

  TimeSlotState copyWith({
    bool? isLoading,
    List<TimeSlotModel>? slots,
    String? errorMessage,
  }) {
    return TimeSlotState(
      isLoading: isLoading ?? this.isLoading,
      slots: slots ?? this.slots,
      errorMessage: errorMessage,
    );
  }
}