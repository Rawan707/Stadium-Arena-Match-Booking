class SeatState {
  final bool isLoading;
  final Set<int> bookedSeats;
  final Set<int> selectedSeats;
  final String? errorMessage;

  const SeatState({
    this.isLoading = false,
    this.bookedSeats = const {},
    this.selectedSeats = const {},
    this.errorMessage,
  });

  SeatState copyWith({   // badal ma a3eed kol el state a3eed elly 3ayzah bs
    bool? isLoading,
    Set<int>? bookedSeats,
    Set<int>? selectedSeats,
    String? errorMessage,
  }) {
    return SeatState(
      isLoading: isLoading ?? this.isLoading,
      bookedSeats: bookedSeats ?? this.bookedSeats,
      selectedSeats: selectedSeats ?? this.selectedSeats,
      errorMessage: errorMessage, // no "??", so an old error is cleared
    );
  }
}