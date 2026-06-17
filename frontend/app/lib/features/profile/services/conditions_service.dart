import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:app/core/api/api_config.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';
import '../models/condition.dart';

/// Raised when the conditions endpoint rejects the request or is unreachable.
/// Carries a user-facing Spanish message for the UI.
class ConditionsException implements Exception {
  final String message;
  ConditionsException(this.message);

  @override
  String toString() => 'ConditionsException: $message';
}

/// Fetches the pre-existing conditions catalogue from the backend. Requires a
/// Firebase JWT, obtained only via [AuthController.requireIdToken] — never
/// instantiates AuthService.
class ConditionsService {
  static const Duration _timeout = Duration(seconds: 10);

  final AuthController _authController;
  final http.Client _client;

  ConditionsService(this._authController, {http.Client? client})
      : _client = client ?? http.Client();

  Future<List<Condition>> fetchConditions() async {
    final token = await _authController.requireIdToken();

    final http.Response response;
    try {
      response = await _client
          .get(
            ApiConfig.conditions,
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw ConditionsException('No se pudo conectar con el servidor');
    } catch (_) {
      throw ConditionsException('No se pudo conectar con el servidor');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ConditionsException(_messageForStatus(response.statusCode));
    }

    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final list = json['conditions'] as List<dynamic>;
      // Preserve the server's alphabetical order — do not re-sort.
      return list
          .map((e) => Condition.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw ConditionsException(
        'No se pudieron obtener las condiciones. Intenta de nuevo',
      );
    }
  }

  String _messageForStatus(int status) {
    switch (status) {
      case 401:
        return 'Tu sesión expiró. Vuelve a iniciar sesión';
      default:
        return 'No se pudieron obtener las condiciones. Intenta de nuevo';
    }
  }
}
