import 'package:material_ui/material_ui.dart';
import 'package:stadium_shared/stadium_shared.dart';

import '../services/vendor_firestore_service.dart';

class SeatsPage extends StatelessWidget {
  final ShowModel show;
  final TimeSlotModel slot;
  const SeatsPage({super.key, required this.show, required this.slot});

  @override
  Widget build(BuildContext context) {
    final service = VendorFirestoreService();
    return Scaffold(
      appBar: AppBar(title: Text('${show.title} · ${slot.name}')),
      body: StreamBuilder<Set<int>>(
        stream: service.bookedSeats(show.id, slot.id),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final booked = snap.data!;
          final sorted = booked.toList()..sort();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Total booked: ${booked.length} / ${show.totalSeats}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              // onSeatTap مش متبعت = read-only للـ vendor
              Expanded(child: SeatLayout(bookedSeats: booked)),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  sorted.isEmpty
                      ? 'No booked seats yet'
                      : 'Booked seats: ${sorted.join(', ')}',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}