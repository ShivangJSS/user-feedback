import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/services/auth_service.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// BLoC responsible for managing the device owner's authentication state.
///
/// All UI elements (the Login screen, app bars showing the signed-in
/// owner, etc.) react to the [AuthState] emitted here. No widget talks to
/// [AuthService] directly.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;

  AuthBloc(this._authService) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthGoogleSignInRequested>(_onGoogleSignInRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
  }

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final user = _authService.currentUser;
    if (user != null) {
      emit(AuthAuthenticated(
        displayName: user.displayName ?? 'Device Owner',
        email: user.email ?? '',
        photoUrl: user.photoURL,
      ));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onGoogleSignInRequested(
    AuthGoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _authService.signInWithGoogle();
      if (user == null) {
        // User cancelled the Google sign-in dialog.
        emit(const AuthUnauthenticated());
        return;
      }
      emit(AuthAuthenticated(
        displayName: user.displayName ?? 'Device Owner',
        email: user.email ?? '',
        photoUrl: user.photoURL,
      ));
    } catch (e) {
      emit(AuthFailure('Sign-in failed: $e'));
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _authService.signOut();
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(AuthFailure('Sign-out failed: $e'));
    }
  }
}
