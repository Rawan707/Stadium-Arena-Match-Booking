import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stadium_shared/stadium_shared.dart';

import '../utils/date_formatter.dart';
import '../widgets/show_image.dart';
import '../widgets/auth/logout_button.dart';

class ShowDetailsScreen extends StatelessWidget {
  final ShowModel show;

  const ShowDetailsScreen({super.key, required this.show});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('shows')
          .doc(show.id)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasData &&
            (!snapshot.data!.exists || snapshot.data!.data() == null)) {
          return Scaffold(
            appBar: AppBar(title: 
              Text(show.title),
              actions: const [
                LogoutButton(),
              ],),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.event_busy_outlined, size: 52),
                    const SizedBox(height: 12),
                    const Text(
                      'This show is no longer available.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back to Shows'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        ShowModel currentShow = show;
        String? parseError;
        if (snapshot.hasData && snapshot.data!.data() != null) {
          try {
            currentShow = ShowModel.fromMap(
              snapshot.data!.id,
              snapshot.data!.data()!,
            );
          } catch (e) {
            parseError = e.toString();
          }
        }

        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final errorBanner = snapshot.hasError
            ? 'Unable to sync live updates: ${snapshot.error}'
            : parseError != null
            ? 'Unable to parse latest show update: $parseError'
            : null;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              currentShow.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: const [LogoutButton()],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShowImage(
                  imageUrl: currentShow.imageUrl,
                  height: 240,
                  width: double.infinity,
                  placeholderIconSize: 64,
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!currentShow.isActive) ...[
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: colorScheme.onErrorContainer,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'This show is currently inactive and unavailable for booking.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (errorBanner != null) ...[
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            errorBanner,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                      Text(
                        currentShow.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          _DetailBadge(
                            icon: Icons.calendar_today_outlined,
                            label: formatShowDate(currentShow.showDate),
                          ),
                          _DetailBadge(
                            icon: Icons.event_seat_outlined,
                            label: '${currentShow.totalSeats} Total Seats',
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'About This Show',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentShow.description.trim().isEmpty
                            ? 'No description available for this show.'
                            : currentShow.description,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.5,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: currentShow.isActive
                      ? () {
                          Navigator.pushNamed(
                            context,
                            '/time-slots',
                            arguments: {
                            'showId': currentShow.id,
                            'showName': currentShow.title,
                             },
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.schedule),
                  label: const Text(
                    'Select Time Slot',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetailBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: colorScheme.onSecondaryContainer),
          const SizedBox(width: 8),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
