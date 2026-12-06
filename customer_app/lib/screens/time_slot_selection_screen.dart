import 'package:material_ui/material_ui.dart';
import 'package:stadium_shared/stadium_shared.dart';

import '../services/seat_service.dart';
import 'seat_selection_screen.dart';

class TimeSlotSelectionScreen extends StatelessWidget {
  final String showId;

  const TimeSlotSelectionScreen({super.key, required this.showId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose a Time Slot')),
      body: StreamBuilder<List<TimeSlotModel>>(
        stream: SeatService().streamTimeSlots(showId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final slots = snapshot.data!;
          if (slots.isEmpty) {
            return const Center(child: Text('No time slots for this show'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: slots.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final slot = slots[i];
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
                  enabled: !soldOut,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            SeatSelectionScreen(showId: showId, slot: slot),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}