import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/time_slot/time_slot_cubit.dart';
import '../cubits/time_slot/time_slot_state.dart';
import '../widgets/auth/logout_button.dart';

class TimeSlotSelectionScreen extends StatelessWidget {
  final String showId;
  final String showName;

  const TimeSlotSelectionScreen({super.key, required this.showId, required this.showName,});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TimeSlotCubit(showId: showId),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Choose a Time Slot',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: const [
            LogoutButton(),
          ],
        ),
        body: BlocBuilder<TimeSlotCubit, TimeSlotState>(
          // kol ma cubit ye3mel emit, el BlocBuilder rebuilds el UI automatically based on the new state
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.errorMessage != null) {
              return Center(child: Text('Error: ${state.errorMessage}'));
            }
            if (state.slots.isEmpty) {
              return const Center(child: Text('No time slots for this show'));
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.slots.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final slot = state.slots[i];
                final soldOut = slot.availableSeats == 0;

                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.access_time),
                    title: Text(slot.name),
                    subtitle: Text(
                      soldOut
                          ? 'Sold out'
                          : '${slot.time}  •  ${slot.availableSeats} seats available',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    enabled: !soldOut, // if soldOut, the ListTile will be disabled and unclickable
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/seats',
                        arguments: {'showId': showId, 'slot': slot, 'showName': showName},
                      );
                    },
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
