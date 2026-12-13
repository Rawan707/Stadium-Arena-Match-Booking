import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Base authentication state
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

// Initial state before checking authentication
class AuthInitial extends AuthState {
  const AuthInitial();
}

// Authentication operation in progress
class AuthLoading extends AuthState {
  const AuthLoading();
}

// Customer is successfully authenticated
class AuthAuthenticated extends AuthState {
  final User user;

  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

// Customer is not authenticated
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

// Authentication operation failed
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
