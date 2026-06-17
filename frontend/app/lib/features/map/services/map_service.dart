import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:app/core/api/api_config.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';
import '../models/place.dart';

class MapException implements Exception {
  final String message;
  const MapException(this.message);
}

class MapService {
  final AuthController _authController;
  final http.Client _http;

  MapService(this._authController, {http.Client? client})
      : _http = client ?? http.Client();

  Future<List<Place>> fetchNearby({
    required double lat,
    required double lon,
    required String keyword,
  }) async {
    final token = await _authController.requireIdToken();
    final uri = ApiConfig.placesNearby(lat: lat, lon: lon, keyword: keyword);

    try {
      final response = await _http.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw MapException(
          'Error al cargar los centros (${response.statusCode})',
        );
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return (body['places'] as List)
          .map((e) => Place.fromJson(e as Map<String, dynamic>))
          .toList();
    } on TimeoutException {
      throw const MapException('La solicitud tardó demasiado. Intenta de nuevo.');
    } on SocketException {
      throw const MapException('Sin conexión. Verifica tu red.');
    }
  }
}
