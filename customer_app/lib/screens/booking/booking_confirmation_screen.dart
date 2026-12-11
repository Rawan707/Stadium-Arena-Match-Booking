import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:stadium_shared/stadium_shared.dart';

import '../../cubits/seat/seat_cubit.dart';
import '../../cubits/seat/seat_state.dart';
import '../../cubits/booking/booking_cubit.dart';
import '../../cubits/booking/booking_state.dart';
import '../../services/booking_service.dart';

class BookingConfirmationScreen extends StatelessWidget {
  final String showId;
  final TimeSlotModel slot;

  const BookingConfirmationScreen({
    super.key,
    required this.showId,
    required this.slot,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BookingCubit(
        bookingService: BookingService(),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Confirm Booking'),
        ),

        body: BlocConsumer<BookingCubit, BookingState>(
          listener: (context, bookingState) {
            if (bookingState is BookingSuccess) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (dialogContext) {
                  return AlertDialog(
                    title: const Text('Booking Successful!'),
                    content: Text(
                      'Your booking has been confirmed.\n'
                      'Booking ID: ${bookingState.bookingId}',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          Navigator.pop(context);
                        },
                        child: const Text('Done'),
                      ),
                    ],
                  );
                },
              );
            }

            if (bookingState is BookingFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(bookingState.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },

          builder: (context, bookingState) {
            return BlocBuilder<SeatCubit, SeatState>(
              builder: (context, seatState) {
                final selectedSeats =
                    seatState.selectedSeats.toList()..sort();

                final isLoading = bookingState is BookingLoading;
                final isSuccess = bookingState is BookingSuccess;

                return Padding(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Booking Summary',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text('Show ID: $showId'),

                      const SizedBox(height: 10),

                      Text('Session: ${slot.name}'),

                      Text('Time: ${slot.time}'),

                      const SizedBox(height: 20),

                      const Text(
                        'Selected Seats',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        selectedSeats.isEmpty
                            ? 'No seats selected'
                            : selectedSeats.join(', '),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Total Seats: ${selectedSeats.length}',
                      ),

                      const Spacer(),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: selectedSeats.isEmpty ||
                                  isLoading ||
                                  isSuccess
                              ? null
                              : () {
                                  final userId =
                                      FirebaseAuth.instance.currentUser?.uid;

                                  if (userId == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Please log in before booking.',
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  context.read<BookingCubit>().confirmBooking(
                                        userId: userId,
                                        showId: showId,
                                        slotId: slot.id,
                                        selectedSeats: selectedSeats,
                                      );
                                },

                          child: isLoading
                              ? const CircularProgressIndicator()
                              : const Text('Confirm Booking'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}