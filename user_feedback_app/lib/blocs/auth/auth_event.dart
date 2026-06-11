part of 'auth_bloc.dart';

/// Base class for all authentication-related events.
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Fired once at app startup to check whether the device owner is already
/// signed in.
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// Fired when the device owner taps "Sign in with Google".
class AuthGoogleSignInRequested extends AuthEvent {
  const AuthGoogleSignInRequested();
}

/// Fired when the device owner requests to sign out.
class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}
