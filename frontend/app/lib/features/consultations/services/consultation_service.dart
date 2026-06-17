import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:app/core/api/api_config.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';
import '../models/consultation.dart';

/// Raised when the consultations / chatbot endpoints reject the request or are
/// unreachable. Carries a user-facing Spanish message for the UI.
class ConsultationException implements Exception {
  final String message;
  ConsultationException(this.message);

  @override
  String toString() => 'ConsultationException: $message';
}

/// Reads and mutates the tutor's consultations via the
/// `/api/v1/consultations` API and the AI chatbot endpoint. Requires a Firebase
/// JWT, obtained only via [AuthController.requireIdToken] — never instantiates
/// AuthService. Mirrors the conventions of `ProfileService`.
class ConsultationService {
  static const Duration _timeout = Duration(seconds: 10);

  // The AI round-trip can take noticeably longer than a plain CRUD call.
  static const Duration _aiTimeout = Duration(seconds: 60);

  final AuthController _authController;
  final http.Client _client;

  ConsultationService(this._authController, {http.Client? client})
      : _client = client ?? http.Client();

  Future<String> _token() => _authController.requireIdToken();

  /// GET /consultations — the tutor's full history, newest first.
  Future<List<Consultation>> fetchConsultations() async {
    final token = await _token();

    final http.Response response;
    try {
      response = await _client
          .get(
            ApiConfig.consultations,
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw ConsultationException('No se pudo conectar con el servidor');
    } catch (_) {
      throw ConsultationException('No se pudo conectar con el servidor');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ConsultationException(_messageForStatus(response.statusCode));
    }

    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final list = json['consultations'] as List<dynamic>;
      return list
          .map((e) => Consultation.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw ConsultationException(
        'No se pudieron cargar las consultas. Intenta de nuevo',
      );
    }
  }

  /// GET /consultations/:id — a single consultation with its full message list.
  Future<Consultation> getConsultation(String id) async {
    final token = await _token();

    final http.Response response;
    try {
      response = await _client
          .get(
            ApiConfig.consultation(id),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw ConsultationException('No se pudo conectar con el servidor');
    } catch (_) {
      throw ConsultationException('No se pudo conectar con el servidor');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ConsultationException(_messageForStatus(response.statusCode));
    }

    return _parseConsultation(response.body);
  }

  /// POST /consultations — opens a new ACTIVE consultation for [childId]. The
  /// title is auto-generated; risk/symptoms/condition start empty and are filled
  /// in by the AI as the conversation progresses.
  Future<Consultation> createConsultation(String childId) async {
    final token = await _token();

    final now = DateTime.now();
    final body = {
      'child_id': childId,
      'title': 'Consulta · ${_titleDate(now)}',
      'status': 'ACTIVE',
      'risk_level': null,
      'symptoms': <String>[],
      'possible_condition': null,
      'started_at': now.toUtc().toIso8601String(),
    };

    final http.Response response;
    try {
      response = await _client
          .post(
            ApiConfig.consultations,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw ConsultationException('No se pudo conectar con el servidor');
    } catch (_) {
      throw ConsultationException('No se pudo conectar con el servidor');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ConsultationException(
        _messageForStatus(response.statusCode, isSave: true),
      );
    }

    return _parseConsultation(response.body);
  }

  /// POST /chatbot/conversation/message — sends the tutor's message; the AI
  /// reply and any assessment updates are persisted server-side. The response is
  /// not consumed here: the caller refetches the consultation to repaint from
  /// server truth.
  Future<void> sendMessage(String consultationId, String text) async {
    final token = await _token();

    final http.Response response;
    try {
      response = await _client
          .post(
            ApiConfig.chatbotMessage,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'consultation_id': consultationId,
              'user_message': text,
            }),
          )
          .timeout(_aiTimeout);
    } on TimeoutException {
      throw ConsultationException(
        'El asistente está tardando demasiado. Intenta de nuevo',
      );
    } catch (_) {
      throw ConsultationException('No se pudo conectar con el servidor');
    }

    if (response.statusCode == 409) {
      throw ConsultationException('Esta consulta está cerrada');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ConsultationException(
        'No se pudo enviar el mensaje. Intenta de nuevo',
      );
    }
  }

  /// PATCH /consultations/:id with `{status: CLOSED}`. The server stamps
  /// `closedAt` and flips the child back to HEALTHY.
  Future<Consultation> closeConsultation(String id) async {
    final token = await _token();

    final http.Response response;
    try {
      response = await _client
          .patch(
            ApiConfig.consultation(id),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'status': 'CLOSED'}),
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw ConsultationException('No se pudo conectar con el servidor');
    } catch (_) {
      throw ConsultationException('No se pudo conectar con el servidor');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ConsultationException(
        _messageForStatus(response.statusCode, isSave: true),
      );
    }

    return _parseConsultation(response.body);
  }

  Consultation _parseConsultation(String responseBody) {
    try {
      final json = jsonDecode(responseBody) as Map<String, dynamic>;
      final raw = json['consultation'] as Map<String, dynamic>;
      return Consultation.fromJson(raw);
    } catch (_) {
      throw ConsultationException(
        'No se pudo cargar la consulta. Intenta de nuevo',
      );
    }
  }

  /// "10 jun 2026" — kept local to avoid coupling the service to UI utilities.
  static String _titleDate(DateTime date) {
    const months = [
      'ene', 'feb', 'mar', 'abr', 'may', 'jun', //
      'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _messageForStatus(int status, {bool isSave = false}) {
    switch (status) {
      case 401:
        return 'Tu sesión expiró. Vuelve a iniciar sesión';
      case 404:
        return 'No se encontró la consulta';
      case 400:
        if (isSave) return 'Datos inválidos. Revisa la información';
        return 'No se pudieron cargar las consultas. Intenta de nuevo';
      default:
        return isSave
            ? 'No se pudieron guardar los cambios. Intenta de nuevo'
            : 'No se pudieron cargar las consultas. Intenta de nuevo';
    }
  }
}
