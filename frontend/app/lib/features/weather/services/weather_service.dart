import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:app/core/api/api_config.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';
import '../models/weather_data.dart';
import 'weather_mapper.dart';

/// Raised when the weather endpoint rejects the request or is unreachable.
/// Carries a user-facing Spanish message for the UI.
class WeatherException implements Exception {
  final String message;
  WeatherException(this.message);

  @override
  String toString() => 'WeatherException: $message';
}

/// Fetches live conditions from the backend. Requires a Firebase JWT, obtained
/// only via [AuthController.requireIdToken] — never instantiates AuthService.
class WeatherService {
  static const Duration _timeout = Duration(seconds: 10);

  final AuthController _authController;
  final http.Client _client;

  WeatherService(this._authController, {http.Client? client})
      : _client = client ?? http.Client();

  Future<WeatherData> fetchWeather() async {
    final token = await _authController.requireIdToken();

    final http.Response response;
    try {
      response = await _client
          .get(
            ApiConfig.weather,
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw WeatherException('No se pudo conectar con el servidor');
    } catch (_) {
      throw WeatherException('No se pudo conectar con el servidor');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw WeatherException(_messageForStatus(response.statusCode));
    }

    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return WeatherMapper.fromApi(json);
    } catch (_) {
      throw WeatherException('No se pudo obtener el clima. Intenta de nuevo');
    }
  }

  String _messageForStatus(int status) {
    switch (status) {
      case 401:
        return 'Tu sesión expiró. Vuelve a iniciar sesión';
      case 502:
        return 'El servicio meteorológico no está disponible. Intenta de nuevo';
      default:
        return 'No se pudo obtener el clima. Intenta de nuevo';
    }
  }
}
