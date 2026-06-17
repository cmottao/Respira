import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:app/core/api/api_config.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';
import '../models/child_profile.dart';

/// Raised when the children endpoint rejects the request or is unreachable.
/// Carries a user-facing Spanish message for the UI.
class ProfileException implements Exception {
  final String message;
  ProfileException(this.message);

  @override
  String toString() => 'ProfileException: $message';
}

/// Reads and mutates the parent's pediatric profiles via the
/// `/api/v1/children` API. Requires a Firebase JWT, obtained only via
/// [AuthController.requireIdToken] — never instantiates AuthService.
class ProfileService {
  static const Duration _timeout = Duration(seconds: 10);

  final AuthController _authController;
  final http.Client _client;

  ProfileService(this._authController, {http.Client? client})
      : _client = client ?? http.Client();

  Future<List<ChildProfile>> fetchProfiles() async {
    final token = await _authController.requireIdToken();

    final http.Response response;
    try {
      response = await _client
          .get(
            ApiConfig.children,
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw ProfileException('No se pudo conectar con el servidor');
    } catch (_) {
      throw ProfileException('No se pudo conectar con el servidor');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ProfileException(_messageForStatus(response.statusCode));
    }

    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final list = json['children'] as List<dynamic>;
      // Preserve the server's order (birth date / alphabetical) — do not re-sort.
      return list
          .map((e) => ChildProfile.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw ProfileException(
        'No se pudo cargar el perfil. Intenta de nuevo',
      );
    }
  }

  /// PATCH /children/:id with the editable fields only. The 2xx response is not
  /// consumed — the caller refetches the list to repaint from server truth.
  Future<void> updateProfile(ChildProfile profile) async {
    final token = await _authController.requireIdToken();

    final http.Response response;
    try {
      response = await _client
          .patch(
            ApiConfig.child(profile.id),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(profile.toPatchJson()),
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw ProfileException('No se pudo conectar con el servidor');
    } catch (_) {
      throw ProfileException('No se pudo conectar con el servidor');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ProfileException(
        _messageForStatus(response.statusCode, isSave: true),
      );
    }
  }

  /// POST /children with the full create body. Returns the new child's `id`
  /// parsed from the 2xx (expected 201) response so the caller can select it
  /// after refetching the list.
  Future<String> createProfile(NewChildDraft draft) async {
    final token = await _authController.requireIdToken();

    final http.Response response;
    try {
      response = await _client
          .post(
            ApiConfig.children,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(draft.toCreateJson()),
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw ProfileException('No se pudo conectar con el servidor');
    } catch (_) {
      throw ProfileException('No se pudo conectar con el servidor');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ProfileException(
        _messageForStatus(response.statusCode, isSave: true),
      );
    }

    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      // The API may wrap the record under `child`, or return it at the top level.
      final child = json['child'];
      final id = (child is Map ? child['id'] : null) ?? json['id'];
      return id as String;
    } catch (_) {
      throw ProfileException(
        'No se pudieron guardar los cambios. Intenta de nuevo',
      );
    }
  }

  /// DELETE /children/:id. Expects 204 (empty body); any 2xx is success and the
  /// body is not parsed.
  Future<void> deleteProfile(String id) async {
    final token = await _authController.requireIdToken();

    final http.Response response;
    try {
      response = await _client
          .delete(
            ApiConfig.child(id),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw ProfileException('No se pudo conectar con el servidor');
    } catch (_) {
      throw ProfileException('No se pudo conectar con el servidor');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ProfileException(_messageForStatus(response.statusCode));
    }
  }

  String _messageForStatus(int status, {bool isSave = false}) {
    switch (status) {
      case 401:
        return 'Tu sesión expiró. Vuelve a iniciar sesión';
      case 404:
        return 'No se encontró el perfil';
      case 400:
        if (isSave) return 'Datos inválidos. Revisa la información';
        return 'No se pudo cargar el perfil. Intenta de nuevo';
      default:
        return isSave
            ? 'No se pudieron guardar los cambios. Intenta de nuevo'
            : 'No se pudo cargar el perfil. Intenta de nuevo';
    }
  }
}
