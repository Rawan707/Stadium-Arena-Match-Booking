import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/booking_service.dart';
import 'booking_state.dart';

class BookingCubit extends Cubit<BookingState> {
  final BookingService _bookingService;

  BookingCubit({
    required BookingService bookingService,
  })  : _bookingService = bookingService,
        super(const BookingInitial());

  Future<void> confirmBooking({
    required String userId,
    required String showId,
    required String slotId,
    required List<int> selectedSeats,
  }) async {
    if (selectedSeats.isEmpty) {
      emit(const BookingFailure('Please select at least one seat.'));
      return;
    }

    emit(const BookingLoading());

    try {
      final bookingId = await _bookingService.confirmBooking(
        userId: userId,
        showId: showId,
        slotId: slotId,
        selectedSeats: selectedSeats,
      );

      emit(BookingSuccess(bookingId));
    } catch (e) {
      emit(BookingFailure(
        e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }
}