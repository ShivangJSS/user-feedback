part of 'auth_bloc.dart';

/// Base class for all authentication states.
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state, before the auth status has been determined.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// The auth status is currently being checked or a sign-in is in progress.
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// The device owner is authenticated.
class AuthAuthenticated extends AuthState {
  final String displayName;
  final String email;
  final String? photoUrl;

  const AuthAuthenticated({
    required this.displayName,
    required this.email,
    this.photoUrl,
  });

  @override
  List<Object?> get props => [displayName, email, photoUrl];
}

/// No device owner is currently signed in.
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Sign-in (or sign-out) failed.
class AuthFailure extends AuthState {
  final String message;

  const AuthFailure(this.message);

  @override
  List<Object?> get props => [message];
}
