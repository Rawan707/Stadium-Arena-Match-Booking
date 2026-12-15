
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stadium_shared/stadium_shared.dart';

import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/shows/presentation/shows_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/notifications/presentation/notification_details_screen.dart';
import '../../features/notifications/logic/notification_cubit.dart';
import '../../features/notifications/logic/notification_state.dart';

class VendorHomePage extends StatefulWidget {
  const VendorHomePage({super.key});

  @override
  State<VendorHomePage> createState() => _VendorHomePageState();
}

class _VendorHomePageState extends State<VendorHomePage> {
  int selectedIndex = 0;

  bool _isFirstNotificationSnapshot = true;

  final Set<String> _knownNotificationIds = {};

  OverlayEntry? _popupEntry;
  Timer? _popupTimer;

  final List<Widget> pages = const [
    DashboardScreen(),
    ShowsScreen(),
    NotificationsScreen(),
  ];

  final List<String> titles = const [
    'Dashboard',
    'My Shows',
    'Notifications',
  ];

  void _listenForNewNotifications(
    BuildContext context,
    NotificationState state,
  ) {
    if (state.isLoading) return;

    // Register existing notifications without showing popups.
    if (_isFirstNotificationSnapshot) {
      _knownNotificationIds.addAll(
        state.notifications.map((notification) => notification.id),
      );

      _isFirstNotificationSnapshot = false;
      return;
    }

    final newNotifications = state.notifications.where(
      (notification) =>
          !_knownNotificationIds.contains(notification.id) &&
          !notification.isRead,
    ).toList();

    _knownNotificationIds.addAll(
      state.notifications.map((notification) => notification.id),
    );

    if (newNotifications.isNotEmpty && _popupEntry == null) {
      _showNotificationBanner(newNotifications.first);
    }
  }

  void _showNotificationBanner(
    VendorNotificationModel notification,
  ) {
    if (!mounted || _popupEntry != null) return;

    final overlay = Overlay.of(context);

    _popupEntry = OverlayEntry(
      builder: (overlayContext) {
        return Positioned(
          top: MediaQuery.of(overlayContext).padding.top + 12,
          left: 16,
          right: 16,
          child: Material(
            color: Colors.transparent,
            child: SafeArea(
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                color: Theme.of(context).cardColor,
                child: InkWell(
                  onTap: () => _openNotification(notification),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.blue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.notifications_active,
                            color: Colors.blue,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                notification.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                notification.message,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Tap to view details',
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Dismiss',
                          onPressed: _dismissPopup,
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(_popupEntry!);

    // Automatically hide after 4 seconds.
    _popupTimer = Timer(
      const Duration(seconds: 4),
      _dismissPopup,
    );
  }

  void _dismissPopup() {
    _popupTimer?.cancel();
    _popupTimer = null;

    _popupEntry?.remove();
    _popupEntry = null;
  }

  Future<void> _openNotification(
    VendorNotificationModel notification,
  ) async {
    _dismissPopup();

    final notificationCubit = context.read<NotificationCubit>();
    final navigator = Navigator.of(context);

    await notificationCubit.markAsRead(notification.id);

    if (!mounted || !navigator.mounted) return;

    await navigator.push(
      MaterialPageRoute(
        builder: (_) => NotificationDetailsScreen(
          notification: notification,
          openedFromPopup: true,
        ),
      ),
    );
  }

  Widget _notificationIcon(
    int unreadCount, {
    required bool selected,
  }) {
    return Badge(
      isLabelVisible: unreadCount > 0,
      label: Text(
        unreadCount > 99 ? '99+' : '$unreadCount',
      ),
      child: Icon(
        selected
            ? Icons.notifications
            : Icons.notifications_outlined,
      ),
    );
  }

  @override
  void dispose() {
    _popupTimer?.cancel();
    _popupEntry?.remove();
    _popupEntry = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<NotificationCubit, NotificationState>(
      listener: _listenForNewNotifications,
      child: BlocBuilder<NotificationCubit, NotificationState>(
        builder: (context, notificationState) {
          final unreadCount = notificationState.notifications
              .where((notification) => !notification.isRead)
              .length;

          return Scaffold(
            appBar: AppBar(
              title: Text(titles[selectedIndex]),
              centerTitle: false,
            ),
            body: pages[selectedIndex],
            bottomNavigationBar: NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                setState(() {
                  selectedIndex = index;
                });
              },
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Home',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.movie_outlined),
                  selectedIcon: Icon(Icons.movie),
                  label: 'Shows',
                ),
                NavigationDestination(
                  icon: _notificationIcon(
                    unreadCount,
                    selected: false,
                  ),
                  selectedIcon: _notificationIcon(
                    unreadCount,
                    selected: true,
                  ),
                  label: 'Notifications',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
