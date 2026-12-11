import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stadium_shared/stadium_shared.dart';

import '../cubits/seat/seat_cubit.dart';
import '../cubits/seat/seat_state.dart';

//import '../cubits/booking/booking_cubit.dart';
import 'booking/booking_confirmation_screen.dart';

class SeatSelectionScreen extends StatelessWidget {
  final String showId;
  final TimeSlotModel slot;

  const SeatSelectionScreen({
    super.key,
    required this.showId,
    required this.slot,
  });

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: Colors.black54),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SeatCubit(showId: showId, slotId: slot.id),   // hena b2a cubit htshtaghal wa tebda2 fetchBookedSeats() wa listen mn el firebase
      child: Scaffold(
        appBar: AppBar(title: Text(slot.name, style: const TextStyle(fontWeight: FontWeight.bold))),
        body: BlocBuilder<SeatCubit, SeatState>(   // BlocBuilder -> widget that rebuilds the UI based on the state of the SeatCubit
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.errorMessage != null) {
              return Center(child: Text('Error: ${state.errorMessage}'));
            }

            final sorted = state.selectedSeats.toList()..sort();  // sort the selected seats in ascending order for display

            return Column(   // stage -> seats -> legend -> continue button
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 60),
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('STAGE'),
                ),
                Expanded(
                  child: SeatLayout(
                    bookedSeats: state.bookedSeats,
                    selectedSeats: state.selectedSeats,
                    onSeatTap: context.read<SeatCubit>().toggleSeat,  // bnb3at toggleSeat bs msh httnafez gher lama customer ye click
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _legendItem(Colors.white, 'Available'),
                    _legendItem(Colors.green, 'Selected'),
                    _legendItem(Colors.grey.shade400, 'Booked'),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        sorted.isEmpty
                            ? 'No seats selected'
                            : 'Selected: ${sorted.join(', ')}',  // join -> convert list of selected seats to a string with commas
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: sorted.isEmpty
                              ? null
                              : () {
                                  // Get the existing SeatCubit
                                  final seatCubit = context.read<SeatCubit>();

                                  // Pass the existing Cubit to the next screen
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => BlocProvider.value(
                                        value: seatCubit,
                                        child: BookingConfirmationScreen(
                                          showId: showId,
                                          slot: slot,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                          child: Text('Continue (${sorted.length} seats)'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}