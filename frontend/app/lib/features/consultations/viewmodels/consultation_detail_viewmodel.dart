import 'package:flutter/foundation.dart';

import 'package:app/features/auth/services/backend_auth_service.dart';
import '../models/consultation.dart';
import '../models/message.dart';
import '../services/consultation_service.dart';

/// Drives a single consultation's chat screen. Holds the current [Consultation]
/// and orchestrates sending messages (optimistic bubble + refetch) and closing.
/// Reused unchanged for closed consultations — it simply never sends.
class ConsultationDetailViewModel extends ChangeNotifier {
  final ConsultationService _service;

  Consultation consultation;

  /// A locally-added user bubble shown immediately after tapping send, until the
  /// server round-trip persists it and the refetch repaints the real history.
  Message? _pendingMessage;

  bool isSending = false;
  bool isClosing = false;
  String? errorMessage;

  ConsultationDetailViewModel(this._service, this.consultation);

  /// Full message list to render: persisted messages plus any optimistic bubble.
  List<Message> get messages => [
        ...consultation.messages,
        ?_pendingMessage,
      ];

  bool get canSend => consultation.isActive && !isSending;

  /// Consume-once error so the screen can show a one-shot SnackBar.
  String? takeError() {
    final e = errorMessage;
    errorMessage = null;
    return e;
  }

  /// Sends [text] to the AI. Adds an optimistic user bubble, then refetches the
  /// consultation to repaint persisted messages + updated assessment. Returns
  /// `true` on success so the composer can clear; on failure the bubble is rolled
  /// back and the typed text is preserved by the caller.
  Future<bool> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || !consultation.isActive || isSending) return false;

    _pendingMessage = Message.local(
      role: MessageRole.user,
      content: trimmed,
      createdAt: DateTime.now(),
    );
    isSending = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _service.sendMessage(consultation.id, trimmed);
      consultation = await _service.getConsultation(consultation.id);
      _pendingMessage = null;
      isSending = false;
      notifyListeners();
      return true;
    } on ConsultationException catch (e) {
      _failSend(e.message);
      return false;
    } on BackendAuthException catch (e) {
      _failSend(e.message);
      return false;
    } catch (_) {
      _failSend('No se pudo enviar el mensaje. Intenta de nuevo');
      return false;
    }
  }

  void _failSend(String message) {
    _pendingMessage = null;
    isSending = false;
    errorMessage = message;
    notifyListeners();
  }

  /// Closes the consultation. Returns `true` on success.
  Future<bool> close() async {
    if (!consultation.isActive || isClosing) return false;
    isClosing = true;
    errorMessage = null;
    notifyListeners();

    try {
      consultation = await _service.closeConsultation(consultation.id);
      isClosing = false;
      notifyListeners();
      return true;
    } on ConsultationException catch (e) {
      _failClose(e.message);
      return false;
    } on BackendAuthException catch (e) {
      _failClose(e.message);
      return false;
    } catch (_) {
      _failClose('No se pudo cerrar la consulta. Intenta de nuevo');
      return false;
    }
  }

  void _failClose(String message) {
    isClosing = false;
    errorMessage = message;
    notifyListeners();
  }
}
