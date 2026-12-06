import 'package:material_ui/material_ui.dart';
import 'package:stadium_shared/stadium_shared.dart';

import '../services/seat_service.dart';

class SeatSelectionScreen extends StatefulWidget {
  final String showId;
  final TimeSlotModel slot;

  const SeatSelectionScreen({
    super.key,
    required this.showId,
    required this.slot,
  });

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final Set<int> _selectedSeats = {};

  // Created once. If this were inside build(), every rebuild would open a new listener.
  late final Stream<Set<int>> _bookedStream =
      SeatService().streamBookedSeats(widget.showId, widget.slot.id);

  void _toggleSeat(int seat) {
    setState(() {
      if (!_selectedSeats.remove(seat)) _selectedSeats.add(seat);
    });
  }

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
    return Scaffold(
      appBar: AppBar(title: Text(widget.slot.name)),
      body: StreamBuilder<Set<int>>(
        stream: _bookedStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final booked = snapshot.data!;

          // If someone else just booked a seat I had selected, remove it from my selection.
          _selectedSeats.removeAll(booked);
          final sorted = _selectedSeats.toList()..sort();

          return Column(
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
                  bookedSeats: booked,
                  selectedSeats: _selectedSeats,
                  onSeatTap: _toggleSeat,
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
                          : 'Selected: ${sorted.join(', ')}',
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        // Validation: disabled until at least one seat is selected
                        onPressed: sorted.isEmpty ? null : () {},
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
    );
  }
}