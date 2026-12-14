
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stadium_shared/stadium_shared.dart';

import '../logic/show_cubit.dart';

class SlotDetailsScreen extends StatelessWidget {
  const SlotDetailsScreen({
    super.key,
    required this.showId,
    required this.slot,
  });

  final String showId;
  final TimeSlotModel slot;

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 17,
          height: 17,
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

  Widget _statCard({
    required String title,
    required int value,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: 8,
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 25),
              const SizedBox(height: 8),
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookedSeatsStream = context
        .read<ShowCubit>()
        .watchBookedSeats(showId, slot.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(slot.name),
      ),
      body: StreamBuilder<Set<int>>(
        stream: bookedSeatsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Failed to load booked seats:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final rawBookedSeats = snapshot.data ?? <int>{};

          // Keep only valid seat numbers.
          final validSeats = Set<int>.from(
            List.generate(slot.totalSeats, (index) => index + 1),
          );

          final bookedSeats =
              rawBookedSeats.intersection(validSeats);

          final totalSeats = slot.totalSeats;
          final bookedCount = bookedSeats.length;
          final availableCount = totalSeats - bookedCount;

          final progress = totalSeats == 0
              ? 0.0
              : bookedCount / totalSeats;

          return Column(
            children: [
              const SizedBox(height: 16),

              // Stage.
              Container(
                width: 190,
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.blueGrey.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.blueGrey.shade300,
                  ),
                ),
                child: const Center(
                  child: Text(
                    'STAGE',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Seat layout.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                  ),
                  child: SeatLayout(
                    bookedSeats: bookedSeats,
                    selectedSeats: const {},
                    onSeatTap: null,
                  ),
                ),
              ),

              // Seat legend.
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 20,
                  runSpacing: 10,
                  children: [
                    _legendItem(
                      Colors.white,
                      'Available',
                    ),
                    _legendItem(
                      Colors.grey.shade400,
                      'Booked',
                    ),
                  ],
                ),
              ),

              // Booking statistics.
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                ),
                child: Row(
                  children: [
                    _statCard(
                      title: 'Booked',
                      value: bookedCount,
                      color: Colors.red.shade700,
                      icon: Icons.event_seat,
                    ),
                    _statCard(
                      title: 'Available',
                      value: availableCount,
                      color: Colors.green.shade700,
                      icon: Icons.chair_outlined,
                    ),
                    _statCard(
                      title: 'Total',
                      value: totalSeats,
                      color: Colors.blue.shade700,
                      icon: Icons.grid_view,
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  20,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Booking progress'),
                        Text(
                          '${(progress * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: 9,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
