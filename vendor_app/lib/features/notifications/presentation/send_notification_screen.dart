import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:googleapis_auth/auth_io.dart';

class SendNotificationScreen extends StatefulWidget {
  const SendNotificationScreen({super.key});

  @override
  State<SendNotificationScreen> createState() =>
      _SendNotificationScreenState();
}

class _SendNotificationScreenState extends State<SendNotificationScreen> {
  final _titleController = TextEditingController(text: 'New Booking');
  final _bodyController = TextEditingController(
    text: 'A customer has successfully booked seats.',
  );
  final _deviceTokenController = TextEditingController(text: 'dHTXp88GSzejF2KPZRCwr6:APA91bH1u7hkwYZjki4vDkqtYeAH8OoU7Re6NsUyTmcXYb41_7mKyMzh7cRE7_dz_XOY4OA7XW_JmbjgAhi269SWSx58ZD34rw3My9D8dOK-wa3vsHZ1npc',
  );

  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    final token = await FirebaseMessaging.instance.getToken();
    if (!mounted || token == null) return;
    _deviceTokenController.text = token;
  }

  Future<void> _sendNotification() async {
    final deviceToken = _deviceTokenController.text.trim();
    if (deviceToken.isEmpty) {
      _showMessage('Device FCM Token is required.');
      return;
    }

    setState(() => _isSending = true);
    AutoRefreshingAuthClient? client;

    try {
      final jsonString = await rootBundle
          .loadString('assets/firebase/service_account.json');
      final jsonMap = jsonDecode(jsonString);

      client = await clientViaServiceAccount(
        ServiceAccountCredentials.fromJson(jsonMap),
        ['https://www.googleapis.com/auth/firebase.messaging'],
      );

      final response = await client.post(
        Uri.parse('https://fcm.googleapis.com/v1/projects/'
            '${jsonMap['project_id']}/messages:send'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': {
            'token': deviceToken,
            'notification': {
              'title': _titleController.text.trim(),
              'body': _bodyController.text.trim(),
            },
            'android': {
              'priority': 'HIGH',
              'notification': {'channel_id': 'vendor_bookings'},
            },
          },
        }),
      );

      _showMessage(response.statusCode == 200
          ? 'Notification sent successfully.'
          : 'Sending failed: ${response.statusCode}\n${response.body}');
    } catch (e) {
      _showMessage('Error: $e');
    } finally {
      client?.close();
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _deviceTokenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send Notification')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Notification Title'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bodyController,
            decoration: const InputDecoration(labelText: 'Notification Body'),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _deviceTokenController,
            decoration: const InputDecoration(labelText: 'Device FCM Token'),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isSending ? null : _sendNotification,
            child: Text(_isSending ? 'Sending...' : 'Send Notification'),
          ),
        ],
      ),
    );
  }
}