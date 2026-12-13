import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/auth_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService;

  late final StreamSubscription<User?> _authSubscription;

  // Constructor
  AuthCubit(this._authService) : super(const AuthInitial()) {
    _authSubscription = _authService.authStateChanges.listen(
      (user) {
        if (isClosed) return;

        if (user != null) {
          emit(AuthAuthenticated(user));
        } else {
          emit(const AuthUnauthenticated());
        }
      },
      onError: (Object error) {
        if (!isClosed) {
          emit(const AuthError('Unable to check authentication status.'));
        }
      },
    );
  }

  // Register a new customer
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (state is AuthLoading) return;

    emit(const AuthLoading());

    try {
      await _authService.register(name: name, email: email, password: password);
    } on FirebaseAuthException catch (e) {
      if (!isClosed) {
        emit(AuthError(_getErrorMessage(e.code)));
      }
    } catch (_) {
      if (!isClosed) {
        emit(const AuthError('Something went wrong. Please try again.'));
      }
    }
  }

  // Login an existing customer
  Future<void> login({required String email, required String password}) async {
    if (state is AuthLoading) return;

    emit(const AuthLoading());

    try {
      await _authService.login(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      if (!isClosed) {
        emit(AuthError(_getErrorMessage(e.code)));
      }
    } catch (_) {
      if (!isClosed) {
        emit(const AuthError('Something went wrong. Please try again.'));
      }
    }
  }

  // Logout the current customer
  Future<void> logout() async {
    if (state is AuthLoading) return;

    try {
      await _authService.logout();
    } catch (_) {
      if (!isClosed) {
        emit(const AuthError('Logout failed. Please try again.'));
      }
    }
  }

  // Get the current customer's UID
  String? get currentUserId => _authService.currentUserId;

  // Convert Firebase errors into readable messages
  String _getErrorMessage(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';

      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Incorrect email or password.';

      case 'email-already-in-use':
        return 'An account already exists with this email.';

      case 'weak-password':
        return 'Please choose a stronger password.';

      case 'user-disabled':
        return 'This account has been disabled.';

      case 'network-request-failed':
        return 'Please check your internet connection.';

      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';

      case 'operation-not-allowed':
        return 'Email and password authentication is unavailable.';

      default:
        return 'Authentication failed. Please try again.';
    }
  }

  // Cancel the Firebase listener when the Cubit is disposed
  @override
  Future<void> close() async {
    await _authSubscription.cancel();
    await super.close();
  }
}
