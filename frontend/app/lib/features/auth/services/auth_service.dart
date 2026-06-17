import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import 'package:app/core/api/api_config.dart';

/// Primary authentication service for the whole application.
///
/// Wraps [FirebaseAuth] (and the Google Sign-In plugin) and exposes the
/// operations the UI needs. This is the only Firebase/Google-facing layer;
/// feature code must reach it through [AuthController].
class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  /// Runs `GoogleSignIn.instance.initialize(...)` exactly once. Cached so a
  /// second sign-in attempt reuses it rather than re-initializing the plugin.
  Future<void>? _googleInit;
  Future<void> _ensureGoogleInitialized() {
    return _googleInit ??= GoogleSignIn.instance.initialize(
      serverClientId: ApiConfig.googleServerClientId.isEmpty
          ? null
          : ApiConfig.googleServerClientId,
    );
  }

  /// The currently signed-in user, or `null` if nobody is authenticated.
  User? get currentUser => _firebaseAuth.currentUser;

  /// Emits on sign-in, sign-out, and token refresh.
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  /// Returns the current user's Firebase ID token (JWT), or `null` if nobody is
  /// signed in. Pass `forceRefresh: true` to bypass the cached token.
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    return user.getIdToken(forceRefresh);
  }

  /// Signs in an existing user with their email and password.
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Shows the Google account picker and signs in to Firebase.
  /// On web uses a popup; on mobile/desktop uses the native picker.
  /// Returns null if the user cancels.
  Future<UserCredential?> signInWithGoogle() async {
    if (kIsWeb) {
      return _signInWithGoogleWeb();
    }
    return _signInWithGoogleNative();
  }

  Future<UserCredential?> _signInWithGoogleWeb() async {
    try {
      final provider = GoogleAuthProvider();
      provider.addScope('email');
      provider.addScope('profile');
      return await _firebaseAuth.signInWithPopup(provider);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' || e.code == 'cancelled-popup-request') {
        return null;
      }
      rethrow;
    }
  }

  Future<UserCredential?> _signInWithGoogleNative() async {
    await _ensureGoogleInitialized();
    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
    final googleAuth = account.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );
    return _firebaseAuth.signInWithCredential(credential);
  }

  /// Signs the current user out.
  Future<void> signOut() => _firebaseAuth.signOut();

  /// Permanently deletes the currently signed-in user's Firebase account.
  /// No-op if nobody is signed in. Deleting also clears the local session.
  Future<void> deleteCurrentUser() async {
    await _firebaseAuth.currentUser?.delete();
  }

  /// Creates a new account with the given email and password.
  Future<UserCredential> createAccount({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Sends a password-reset email to the given address.
  Future<void> resetPassword({required String email}) {
    return _firebaseAuth.sendPasswordResetEmail(email: email);
  }
}

/// Maps a [FirebaseAuthException] to a user-facing Spanish message.
String authErrorMessage(FirebaseAuthException e) {
  switch (e.code) {
    case 'invalid-email':
      return 'Correo no válido';
    case 'user-disabled':
      return 'Esta cuenta ha sido deshabilitada';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Correo o contraseña incorrectos';
    case 'email-already-in-use':
      return 'Ya existe una cuenta con este correo';
    case 'account-exists-with-different-credential':
      return 'Ya existe una cuenta con este correo. Inicia sesión con tu correo y contraseña';
    case 'weak-password':
      return 'La contraseña es demasiado débil';
    case 'network-request-failed':
      return 'Error de conexión. Revisa tu internet';
    case 'too-many-requests':
      return 'Demasiados intentos. Intenta más tarde';
    default:
      return 'Ocurrió un error. Intenta de nuevo';
  }
}
