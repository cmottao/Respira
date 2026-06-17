import 'package:flutter/foundation.dart';

import 'package:app/features/auth/services/backend_auth_service.dart';
import 'package:app/features/profile/models/child_profile.dart';
import 'package:app/features/profile/services/profile_service.dart';
import '../models/consultation.dart';
import '../services/consultation_service.dart';

enum ConsultationsState { idle, loading, loaded, error }

/// Owns the consultations list shown in the "Consultas" tab: active ones first,
/// closed ones below as history. Also backs the "New Consultation" child picker
/// (the eligible-children list and the create call) so the UI stays logic-free.
class ConsultationsViewModel extends ChangeNotifier {
  final ConsultationService _service;
  final ProfileService _profileService;

  ConsultationsState state = ConsultationsState.idle;
  List<Consultation> _consultations = [];
  String? errorMessage;

  ConsultationsViewModel(this._service, this._profileService);

  bool get isLoading =>
      state == ConsultationsState.loading && _consultations.isEmpty;
  bool get hasError => state == ConsultationsState.error;
  bool get hasData => state == ConsultationsState.loaded;
  bool get isEmpty => hasData && _consultations.isEmpty;

  /// Active consultations, newest first (server already orders by `startedAt`).
  List<Consultation> get active =>
      _consultations.where((c) => c.isActive).toList();

  /// Closed consultations (history), newest first.
  List<Consultation> get closed =>
      _consultations.where((c) => c.isClosed).toList();

  /// Child ids that already have an ACTIVE consultation — such children are
  /// disabled in the picker (one active consultation per child).
  Set<String> get activeChildIds =>
      active.map((c) => c.childId).toSet();

  Future<void> load() async {
    state = ConsultationsState.loading;
    notifyListeners();
    try {
      _consultations = await _service.fetchConsultations();
      state = ConsultationsState.loaded;
    } on ConsultationException catch (e) {
      errorMessage = e.message;
      state = ConsultationsState.error;
    } on BackendAuthException catch (e) {
      errorMessage = e.message;
      state = ConsultationsState.error;
    } catch (_) {
      errorMessage = 'No se pudieron cargar las consultas. Intenta de nuevo';
      state = ConsultationsState.error;
    }
    notifyListeners();
  }

  /// Silent refetch used after returning from the chat screen or creating a
  /// consultation — keeps the current list visible while it reloads.
  Future<void> refresh() => load();

  /// Children list for the picker. Surfaces exceptions to the caller so the
  /// sheet can show an inline error.
  Future<List<ChildProfile>> fetchChildren() {
    return _profileService.fetchProfiles();
  }

  /// Opens a new consultation for [childId] and returns it so the caller can
  /// navigate straight to the chat screen.
  Future<Consultation> createConsultation(String childId) {
    return _service.createConsultation(childId);
  }
}
