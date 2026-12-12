import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../widgets/auth/logout_button.dart';

class AuthTestScreen extends StatelessWidget {
  const AuthTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text('Stadium Arena'),
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        actions: const [LogoutButton(), SizedBox(width: 16)],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.greenAccent,
                size: 80,
              ),

              const SizedBox(height: 24),

              const Text(
                'Authentication Successful!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'Email: ${user?.email ?? "Unknown"}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),

              const SizedBox(height: 12),

              SelectableText(
                'Customer UID: ${user?.uid ?? "Unknown"}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFA78BFA), fontSize: 14),
              ),

              const SizedBox(height: 24),

              const Text(
                'Temporary authentication testing screen',
                style: TextStyle(color: Colors.white54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
