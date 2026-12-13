import 'package:material_ui/material_ui.dart';
import 'package:stadium_shared/stadium_shared.dart';

import '../services/vendor_firestore_service.dart';
import 'seats_page.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = VendorFirestoreService();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: service.markAllRead,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: StreamBuilder<List<VendorNotificationModel>>(
        stream: service.notifications(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data!;
          if (items.isEmpty) {
            return const Center(child: Text('No notifications yet'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final n = items[i];
              return ListTile(
                tileColor: n.isRead
                    ? null
                    : Theme.of(context).colorScheme.primaryContainer
                        .withValues(alpha: 0.4),
                leading: Icon(
                  n.isRead
                      ? Icons.notifications_none
                      : Icons.notifications_active,
                ),
                title: Text(
                  n.title,
                  style: TextStyle(
                    fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '${n.message}\nTotal booked: ${n.totalBookedSeats}',
                ),
                isThreeLine: true,
                onTap: () async {
                  final nav = Navigator.of(context);
                  await service.markRead(n.id);
                  final show = await service.getShow(n.showId);
                  final slot = await service.getSlot(n.showId, n.slotId);
                  if (show != null && slot != null) {
                    nav.push(MaterialPageRoute(
                      builder: (_) => SeatsPage(show: show, slot: slot),
                    ));
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}