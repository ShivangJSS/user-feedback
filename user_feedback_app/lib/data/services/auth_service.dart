import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Wraps Firebase Authentication + Google Sign-In.
///
/// Only the device owner (the single Google account that signs in on this
/// device) is expected to authenticate through this service. The resulting
/// [User] is treated as the "device owner" throughout the app.
class AuthService {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  AuthService({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  /// Stream of auth state changes. Emits `null` when signed out.
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  /// The currently signed-in device owner, or `null` if not signed in.
  User? get currentUser => _firebaseAuth.currentUser;

  bool get isSignedIn => currentUser != null;

  /// Signs the device owner in via Google, returning the resulting
  /// Firebase [User].
  ///
  /// Throws a [FirebaseAuthException] (or [Exception]) if sign-in fails or
  /// is cancelled by the user.
  Future<User?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      // User cancelled the sign-in flow.
      return null;
    }

    final googleAuth = await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    return userCredential.user;
  }

  /// Signs the device owner out of both Google and Firebase.
  Future<void> signOut() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }
}
