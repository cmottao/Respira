import 'package:flutter/foundation.dart';

import 'package:app/features/auth/services/backend_auth_service.dart';
import '../models/child_profile.dart';
import '../models/condition.dart';
import '../services/conditions_service.dart';
import '../services/profile_service.dart';

enum ProfileState { idle, loading, loaded, error }

class ProfileViewModel extends ChangeNotifier {
  final ProfileService _service;
  final ConditionsService _conditions;

  ProfileState state = ProfileState.idle;
  List<ChildProfile> children = [];
  List<Condition> conditions = [];
  int selectedIndex = 0;
  String? errorMessage;

  bool isSaving = false;
  String? saveError;

  bool isDeleting = false;
  String? deleteError;

  /// Bumped on every successful (re)fetch so the screen can tell that the data
  /// under [selectedIndex] changed and resync its form, even when the index is
  /// unchanged.
  int fetchRevision = 0;

  ProfileViewModel(this._service, this._conditions);

  bool get isLoading => state == ProfileState.loading;
  bool get hasError => state == ProfileState.error;
  bool get hasData => state == ProfileState.loaded;
  bool get isEmpty => hasData && children.isEmpty;

  ChildProfile? get selectedChild => hasData && selectedIndex < children.length
      ? children[selectedIndex]
      : null;

  Future<void> load() async {
    state = ProfileState.loading;
    selectedIndex = 0;
    notifyListeners();
    try {
      await _fetch();
      state = ProfileState.loaded;
    } on ProfileException catch (e) {
      errorMessage = e.message;
      state = ProfileState.error;
    } on ConditionsException catch (e) {
      errorMessage = e.message;
      state = ProfileState.error;
    } on BackendAuthException catch (e) {
      errorMessage = e.message;
      state = ProfileState.error;
    } catch (_) {
      errorMessage = 'No se pudo cargar el perfil. Intenta de nuevo';
      state = ProfileState.error;
    }
    notifyListeners();
  }

  /// Repopulates [children]/[conditions] from the server, clamps the selection
  /// into range, and bumps [fetchRevision].
  Future<void> _fetch() async {
    final results = await Future.wait([
      _service.fetchProfiles(),
      _conditions.fetchConditions(),
    ]);
    children = results[0] as List<ChildProfile>;
    conditions = results[1] as List<Condition>;
    if (selectedIndex >= children.length) {
      selectedIndex = children.isEmpty ? 0 : children.length - 1;
    }
    fetchRevision++;
  }

  void selectChild(int index) {
    if (index == selectedIndex || index < 0 || index >= children.length) return;
    selectedIndex = index;
    notifyListeners();
  }

  Future<bool> save(ChildProfile updated) async {
    if (isSaving || isDeleting) return false;
    isSaving = true;
    saveError = null;
    notifyListeners();
    try {
      await _service.updateProfile(updated);
      // Server is the source of truth: discard the local edit and refetch.
      await _fetch();
      isSaving = false;
      notifyListeners();
      return true;
    } on ProfileException catch (e) {
      saveError = e.message;
      isSaving = false;
      notifyListeners();
      return false;
    } catch (_) {
      saveError = 'No se pudieron guardar los cambios. Intenta de nuevo';
      isSaving = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> createProfile(NewChildDraft draft) async {
    if (isSaving || isDeleting) return false;
    isSaving = true;
    saveError = null;
    notifyListeners();
    try {
      final newId = await _service.createProfile(draft);
      // Server is the source of truth: refetch, then select the new child so
      // the profile screen shows it (the API may not place it last).
      await _fetch();
      final index = children.indexWhere((c) => c.id == newId);
      if (index >= 0) selectedIndex = index;
      isSaving = false;
      notifyListeners();
      return true;
    } on ProfileException catch (e) {
      saveError = e.message;
      isSaving = false;
      notifyListeners();
      return false;
    } catch (_) {
      saveError = 'No se pudieron guardar los cambios. Intenta de nuevo';
      isSaving = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSelected() async {
    if (isSaving || isDeleting) return false;
    final child = selectedChild;
    if (child == null) return false;
    isDeleting = true;
    deleteError = null;
    notifyListeners();
    try {
      await _service.deleteProfile(child.id);
      await _fetch();
      isDeleting = false;
      notifyListeners();
      return true;
    } on ProfileException catch (e) {
      deleteError = e.message;
      isDeleting = false;
      notifyListeners();
      return false;
    } catch (_) {
      deleteError = 'No se pudo eliminar el perfil. Intenta de nuevo';
      isDeleting = false;
      notifyListeners();
      return false;
    }
  }
}
