import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/features/auth/services/auth_service.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';
import 'package:app/shared/widgets/error_view.dart';
import 'package:app/shared/widgets/loading_placeholder.dart';
import 'package:app/shared/widgets/primary_button.dart';
import '../models/child_profile.dart';
import '../services/conditions_service.dart';
import '../services/profile_photo_service.dart';
import '../services/profile_service.dart';
import '../viewmodels/profile_viewmodel.dart';
import '../widgets/conditions_grid.dart';
import '../widgets/personal_info_form.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/profile_hero.dart';
import '../widgets/section_header.dart';
import 'add_child_screen.dart';

class ProfileScreen extends StatefulWidget {
  final AuthController authController;

  const ProfileScreen({super.key, required this.authController});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileViewModel _vm;

  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();

  Gender _gender = Gender.female;
  DateTime? _birthDate;
  Set<String> _activeConditions = {};

  String? _photoPath;
  bool _unsavedChanges = false;

  /// Set while controllers are written programmatically, so the resulting
  /// change events don't get mistaken for user edits.
  bool _syncing = false;

  /// Index + fetch revision the form currently reflects. The revision lets us
  /// detect a refetch that replaced the data under the same index.
  int? _syncedIndex;
  int? _syncedRevision;

  @override
  void initState() {
    super.initState();
    _unsavedChanges = false;
    _vm = ProfileViewModel(
      ProfileService(widget.authController),
      ConditionsService(widget.authController),
    );
    _vm.addListener(_handleVmUpdate);
    for (final c in [_weightCtrl, _heightCtrl]) {
      c.addListener(_markDirty);
    }
    _vm.load();
  }

  @override
  void dispose() {
    _vm.removeListener(_handleVmUpdate);
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _vm.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (_syncing) return;
    if (!_unsavedChanges) setState(() => _unsavedChanges = true);
  }

  void _handleVmUpdate() {
    if (!_vm.hasData) return;
    final child = _vm.selectedChild;
    if (child == null) return; // empty state — nothing to sync
    if (_syncedIndex != _vm.selectedIndex ||
        _syncedRevision != _vm.fetchRevision) {
      _syncControllersTo(child);
    }
  }

  void _syncControllersTo(ChildProfile c) {
    setState(() {
      _syncing = true;
      _weightCtrl.text = c.weightKg.toString();
      _heightCtrl.text = c.heightCm.toString();
      _gender = c.gender;
      _birthDate = c.birthDate;
      _activeConditions = {...c.conditions};
      _syncedIndex = _vm.selectedIndex;
      _syncedRevision = _vm.fetchRevision;
      _unsavedChanges = false;
      _syncing = false;
      _photoPath = ProfilePhotoService.getPhotoPath(c.id);
    });
  }

  Future<void> _onPickPhoto() async {
    final child = _vm.selectedChild;
    if (child == null) return;
    try {
      final path = await ProfilePhotoService.pickAndSavePhoto(child.id);
      if (path != null && mounted) setState(() => _photoPath = path);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir la galería. Intenta de nuevo.')),
        );
      }
    }
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _birthDate) {
      setState(() => _birthDate = picked);
      _markDirty();
    }
  }

  void _toggleCondition(String id) {
    setState(() {
      if (_activeConditions.contains(id)) {
        _activeConditions.remove(id);
      } else {
        _activeConditions.add(id);
      }
    });
    _markDirty();
  }

  Future<void> _onSave() async {
    final weight = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.'));
    final height = double.tryParse(_heightCtrl.text.trim().replaceAll(',', '.'));
    if (weight == null || height == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Peso y talla deben ser números válidos')),
      );
      return;
    }
    final updated = _vm.selectedChild!.copyWith(
      birthDate: _birthDate,
      gender: _gender,
      weightKg: weight,
      heightCm: height,
      conditions: {..._activeConditions},
    );
    final ok = await _vm.save(updated);
    if (!mounted) return;
    if (ok) {
      // The refetch resyncs the form via _handleVmUpdate; just confirm.
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Cambios guardados')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_vm.saveError ?? 'No se pudieron guardar los cambios'),
        ),
      );
    }
  }

  Future<void> _onDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar perfil'),
        content: const Text('¿Seguro que deseas eliminar este perfil?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    final ok = await _vm.deleteSelected();
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Perfil eliminado')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_vm.deleteError ?? 'No se pudo eliminar el perfil'),
        ),
      );
    }
  }

  Future<void> _onLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Seguro que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await AuthService().signOut();
    }
  }

  Future<void> _onAddChild() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddChildScreen(vm: _vm, conditions: _vm.conditions),
      ),
    );
    // On success the shared VM already refetched and selected the new child,
    // notifying _handleVmUpdate; nothing more to do here.
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        if (_vm.isLoading) return const LoadingPlaceholder();
        if (_vm.hasError) {
          return ErrorView(
            message: _vm.errorMessage ?? 'Error desconocido',
            onRetry: _vm.load,
            icon: Icons.person_off,
          );
        }
        return _buildBody();
      },
    );
  }

  Widget _buildBody() {
    final child = _vm.selectedChild;
    return Scaffold(
      backgroundColor: AppColors.surfaceSecondary,
      body: Column(
        children: [
          ProfileHero(
            childNames: _vm.children.map((c) => c.shortName).toList(),
            selectedIndex: _vm.selectedIndex,
            onSelectChild: _vm.selectChild,
            onAddChild: _onAddChild,
            onLogout: _onLogout,
          ),
          Expanded(
            child: child == null
                ? _buildEmptyState()
                : _buildChildContent(child),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32),
        child: Text(
          'Aún no tienes perfiles.\nHaz clic en "Agregar niño" para empezar',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: AppColors.textMuted,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _buildChildContent(ChildProfile child) {
    final mutating = _vm.isSaving || _vm.isDeleting;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Center(
            child: ProfileAvatar(
              name: child.shortName,
              ageLabel: child.ageLabel,
              photoPath: _photoPath,
              onPickPhoto: _onPickPhoto,
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader('Información personal'),
          const SizedBox(height: 10),
          PersonalInfoForm(
            weightCtrl: _weightCtrl,
            heightCtrl: _heightCtrl,
            gender: _gender,
            onGenderChanged: (g) {
              setState(() => _gender = g);
              _markDirty();
            },
            birthDateLabel: _birthDate == null
                ? ''
                : child.copyWith(birthDate: _birthDate).birthDateLabel,
            onPickBirthDate: _pickBirthDate,
          ),
          const SizedBox(height: 24),
          const SectionHeader('Condiciones preexistentes'),
          const SizedBox(height: 10),
          ConditionsGrid(
            conditions: _vm.conditions,
            active: _activeConditions,
            onToggle: _toggleCondition,
          ),
          if (_unsavedChanges) ...[
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: PrimaryButton(
                label: 'Guardar cambios',
                onPressed: _onSave,
                isLoading: _vm.isSaving,
              ),
            ),
          ],
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: mutating ? null : _onDelete,
              icon: _vm.isDeleting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.pinHospital,
                      ),
                    )
                  : const Icon(Icons.delete_outline),
              label: const Text('Eliminar perfil'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.pinHospital,
                side: const BorderSide(color: AppColors.pinHospital),
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
