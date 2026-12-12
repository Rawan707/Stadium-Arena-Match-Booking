import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  StreamSubscription? _sub;
  bool _firstSnapshot = true;

  Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      settings: const InitializationSettings(android: androidInit),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _sub?.cancel();
    _sub = FirebaseFirestore.instance
        .collection('vendor_notifications')
        .where('isRead', isEqualTo: false)
        .snapshots()
        .listen((snap) {
      // أول snapshot = الإشعارات القديمة، متظهرش popup ليها (بتظهر في الصفحة)
      if (_firstSnapshot) {
        _firstSnapshot = false;
        return;
      }
      for (final change in snap.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final d = change.doc.data();
          if (d != null) _show(d['title'] ?? 'New Booking', d['message'] ?? '');
        }
      }
    });
  }

  Future<void> _show(String title, String body) {
    return _plugin.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'bookings',
          'Bookings',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}