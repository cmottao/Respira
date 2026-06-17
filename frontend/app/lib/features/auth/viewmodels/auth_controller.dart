import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';
import '../services/backend_auth_service.dart';

enum AuthStatus { unknown, authenticating, authenticated, unauthenticated }

/// Single source of truth for authentication. Orchestrates Firebase → JWT →
/// custom backend so the user only reaches the home shell when both confirm
/// them. The [AuthGate] listens to this controller's [status].
class AuthController extends ChangeNotifier {
  final AuthService _authService;
  final BackendAuthService _backend;

  AuthStatus status = AuthStatus.unknown;
  String? errorMessage;

  late final StreamSubscription<User?> _sub;

  AuthController(this._authService, this._backend) {
    _sub = _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  /// Reacts to Firebase sign-out and to a cold-start persisted session. Explicit
  /// sign-in/sign-up flows move [status] off `unknown` before Firebase emits, so
  /// their (and later token-refresh) events fall through the `unknown` guard.
  Future<void> _onAuthStateChanged(User? user) async {
    if (user == null) {
      _set(AuthStatus.unauthenticated);
      return;
    }

    // Only the genuine first launch with a remembered session re-validates the
    // backend; once status has moved past `unknown` an explicit flow or a prior
    // validation already owns it.
    if (status != AuthStatus.unknown) return;

    _set(AuthStatus.authenticating);
    try {
      await _backend.verifySignIn(await requireIdToken());
      _set(AuthStatus.authenticated);
    } catch (e) {
      await _rollback(e);
    }
  }

  /// Firebase sign-in followed by backend validation. Any failure rolls the
  /// Firebase session back so the user never reaches the home shell.
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _runFlow(() async {
      await _authService.signIn(email: email, password: password);
      await _backend.verifySignIn(await requireIdToken());
    });
  }

  /// Firebase account creation followed by backend registration, passing the
  /// collected first and last name. If the backend rejects the brand-new
  /// account, the just-created Firebase user is deleted so it does not linger
  /// as an orphan and a retry can recreate it cleanly.
  Future<void> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    await _runFlow(() async {
      await _authService.createAccount(email: email, password: password);
      try {
        await _backend.verifySignUp(
          await requireIdToken(),
          firstName,
          lastName,
        );
      } catch (e) {
        await _deleteOrphanedAccount();
        rethrow;
      }
    });
  }

  /// Google sign-in through the native account picker. A single button serves
  /// both new and returning users: [UserCredential.additionalUserInfo] decides
  /// whether the backend is hit with sign-up (new) or sign-in (returning). A
  /// cancelled picker returns the user to the login screen with no error.
  ///
  /// Mirrors [_runFlow] rather than reusing it because of the cancel early-exit
  /// and the new/returning branch. Setting [status] to `authenticating` up front
  /// makes the Firebase stream listener skip the credential event and blocks a
  /// second picker while one is in flight.
  Future<void> signInWithGoogle() async {
    errorMessage = null;
    _set(AuthStatus.authenticating);
    try {
      final credential = await _authService.signInWithGoogle();
      if (credential == null) {
        // User dismissed the picker: clean return to the login screen.
        _set(AuthStatus.unauthenticated);
        return;
      }

      final token = await requireIdToken();
      if (credential.additionalUserInfo?.isNewUser ?? false) {
        final (firstName, lastName) = _splitDisplayName(
          credential.user?.displayName,
        );
        try {
          await _backend.verifySignUp(token, firstName, lastName);
        } catch (e) {
          await _deleteOrphanedAccount();
          rethrow;
        }
      } else {
        await _backend.verifySignIn(token);
      }
      _set(AuthStatus.authenticated);
    } catch (e) {
      await _rollback(e);
    }
  }

  Future<void> signOut() => _authService.signOut();

  Future<void> resetPassword({required String email}) =>
      _authService.resetPassword(email: email);

  /// Consumes the pending error message so a screen only shows it once.
  String? takeError() {
    final msg = errorMessage;
    errorMessage = null;
    return msg;
  }

  /// Runs an explicit auth flow, mapping failures to a rollback + user message.
  /// Setting [status] to `authenticating` first is what makes the Firebase
  /// stream listener skip the in-flight sign-in event.
  Future<void> _runFlow(Future<void> Function() flow) async {
    errorMessage = null;
    _set(AuthStatus.authenticating);
    try {
      await flow();
      _set(AuthStatus.authenticated);
    } catch (e) {
      await _rollback(e);
    }
  }

  /// Splits a Google `displayName` into (firstName, lastName) on the first run
  /// of whitespace. Guarantees two non-null fields for `verifySignUp` even when
  /// the account has no name (some Google accounts expose a null displayName).
  (String, String) _splitDisplayName(String? displayName) {
    final name = (displayName ?? '').trim();
    if (name.isEmpty) return ('Usuario', '');
    final match = RegExp(r'\s+').firstMatch(name);
    if (match == null) return (name, '');
    return (name.substring(0, match.start), name.substring(match.end));
  }

  Future<String> requireIdToken() async {
    final token = await _authService.getIdToken(forceRefresh: true);
    if (token == null) {
      throw BackendAuthException('No se pudo validar tu sesión');
    }
    return token;
  }

  /// Best-effort removal of the Firebase account created moments earlier when
  /// the backend then refused to register it. Swallows deletion errors so the
  /// caller can surface the original (backend) failure; the subsequent rollback
  /// still signs the session out as a fallback.
  Future<void> _deleteOrphanedAccount() async {
    try {
      await _authService.deleteCurrentUser();
    } catch (_) {
      // Ignore: the meaningful error is the backend failure being rethrown.
    }
  }

  /// Signs out of Firebase (when it had signed in) and surfaces a message after
  /// a failure, leaving the user on the auth screen.
  Future<void> _rollback(Object error) async {
    debugPrint('[AuthController] _rollback type=${error.runtimeType}: $error');
    if (error is FirebaseAuthException) {
      errorMessage = authErrorMessage(error);
    } else if (error is BackendAuthException) {
      errorMessage = error.message;
      await _authService.signOut();
    } else {
      errorMessage = 'No se pudo conectar con el servidor';
      await _authService.signOut();
    }
    _set(AuthStatus.unauthenticated);
  }

  void _set(AuthStatus next) {
    status = next;
    notifyListeners();
  }
}
