import 'package:material_ui/material_ui.dart';
import 'package:stadium_shared/stadium_shared.dart';

import '../services/vendor_firestore_service.dart';
import 'seats_page.dart';

class ShowSlotsPage extends StatelessWidget {
  final ShowModel show;
  const ShowSlotsPage({super.key, required this.show});

  @override
  Widget build(BuildContext context) {
    final service = VendorFirestoreService();
    return Scaffold(
      appBar: AppBar(title: Text(show.title)),
      body: StreamBuilder<List<TimeSlotModel>>(
        stream: service.slots(show.id),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final slots = snap.data!;
          if (slots.isEmpty) {
            return const Center(child: Text('No sessions for this show'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: slots.length,
            itemBuilder: (_, i) {
              final slot = slots[i];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.access_time),
                  title: Text(slot.name),
                  subtitle: Text(slot.time),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SeatsPage(show: show, slot: slot),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}