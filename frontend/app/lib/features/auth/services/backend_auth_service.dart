import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:app/core/api/api_config.dart';

/// Raised when the backend rejects the request or is unreachable. Carries a
/// user-facing Spanish message for the UI.
class BackendAuthException implements Exception {
  final String message;
  BackendAuthException(this.message);

  @override
  String toString() => 'BackendAuthException: $message';
}

/// Validates a Firebase user against our custom backend. A 2xx response means
/// the backend recognizes/registers the user; anything else throws.
class BackendAuthService {
  static const Duration _timeout = Duration(seconds: 10);

  final http.Client _client;

  BackendAuthService({http.Client? client}) : _client = client ?? http.Client();

  /// Confirms an existing user. POST /auth/signin with the Firebase JWT.
  Future<void> verifySignIn(String idToken) {
    return _post(ApiConfig.signin, idToken);
  }

  /// Registers/recognizes a new user. POST /auth/signup with the Firebase JWT
  /// and the collected first and last name.
  Future<void> verifySignUp(String idToken, String firstName, String lastName) {
    return _post(
      ApiConfig.signup,
      idToken,
      body: {'first_name': firstName, 'last_name': lastName},
    );
  }

  Future<void> _post(
    Uri url,
    String idToken, {
    Map<String, dynamic>? body,
  }) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            url,
            headers: {
              'Authorization': 'Bearer $idToken',
              'Content-Type': 'application/json',
            },
            body: body == null ? null : jsonEncode(body),
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw BackendAuthException('No se pudo conectar con el servidor');
    } catch (_) {
      throw BackendAuthException('No se pudo conectar con el servidor');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw BackendAuthException('No pudimos validar tu cuenta. Intenta de nuevo');
    }
  }
}
