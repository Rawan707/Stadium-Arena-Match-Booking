import 'package:material_ui/material_ui.dart';
import 'package:stadium_shared/stadium_shared.dart';

import '../services/vendor_firestore_service.dart';
import 'show_slots_page.dart';
import 'notifications_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = VendorFirestoreService();
    return Scaffold(
     appBar: AppBar(
       title: const Text('Vendor Dashboard'),
       actions: [
         StreamBuilder<int>(
           stream: service.unreadCount(),
           builder: (context, snap) {
             final count = snap.data ?? 0;
             return IconButton(
               icon: Badge(
                 isLabelVisible: count > 0,
                 label: Text('$count'),
                 child: const Icon(Icons.notifications),
               ),
               onPressed: () => Navigator.push(
                 context,
                 MaterialPageRoute(builder: (_) => const NotificationsPage()),
               ),
             );
           },
         ),
       ],
     ),
      body: StreamBuilder<List<ShowModel>>(
        stream: service.shows(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final shows = snap.data!;
          if (shows.isEmpty) return const Center(child: Text('No shows yet'));

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: shows.length,
            itemBuilder: (_, i) {
              final show = shows[i];
              return Card(
                child: ListTile(
                  leading: show.imageUrl.isEmpty
                      ? const Icon(Icons.stadium, size: 40)
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            show.imageUrl,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.broken_image),
                          ),
                        ),
                  title: Text(show.title),
                  subtitle: Text(show.showDate.toString().substring(0, 10)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ShowSlotsPage(show: show),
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