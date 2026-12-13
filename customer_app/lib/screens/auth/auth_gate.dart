import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubits/auth/auth_cubit.dart';
import '../../cubits/auth/auth_state.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class AuthGate extends StatefulWidget {
  final Widget authenticatedScreen;

  const AuthGate({super.key, required this.authenticatedScreen});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _showRegister = false;

  void _toggleScreen() {
    setState(() {
      _showRegister = !_showRegister;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        // Wait until Firebase checks the current session.
        if (state is AuthInitial) {
          return const Scaffold(
            backgroundColor: Color(0xFF0F172A),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF8B5CF6)),
            ),
          );
        }

        // Display the protected customer application.
        final isAuthenticated = context.read<AuthCubit>().currentUserId != null;

        if (isAuthenticated) {
          return widget.authenticatedScreen;
        }

        // Display the selected authentication form.
        if (_showRegister) {
          return RegisterScreen(onLogin: _toggleScreen);
        }

        return LoginScreen(onRegister: _toggleScreen);
      },
    );
  }
}
