import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/shared/widgets/primary_button.dart';
import '../models/child_profile.dart';
import '../models/condition.dart';
import '../viewmodels/profile_viewmodel.dart';
import '../widgets/conditions_grid.dart';
import '../widgets/personal_info_form.dart';
import '../widgets/section_header.dart';

/// Form for creating a new pediatric profile. Shares the source-of-truth
/// [ProfileViewModel] with [ProfileScreen]; on success the VM has already
/// refetched and selected the new child, so this screen just pops.
class AddChildScreen extends StatefulWidget {
  final ProfileViewModel vm;
  final List<Condition> conditions;

  const AddChildScreen({
    super.key,
    required this.vm,
    required this.conditions,
  });

  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();

  Gender _gender = Gender.female;
  DateTime? _birthDate;
  final Set<String> _activeConditions = {};

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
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
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onSave() async {
    final firstName = _firstNameCtrl.text.trim();
    final lastName = _lastNameCtrl.text.trim();
    if (firstName.isEmpty || lastName.isEmpty) {
      _showError('Nombres y apellidos son obligatorios');
      return;
    }
    if (_birthDate == null) {
      _showError('Selecciona la fecha de nacimiento');
      return;
    }
    final weight = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.'));
    final height = double.tryParse(_heightCtrl.text.trim().replaceAll(',', '.'));
    if (weight == null || height == null) {
      _showError('Peso y talla deben ser números válidos');
      return;
    }

    final draft = NewChildDraft(
      firstName: firstName,
      lastName: lastName,
      birthDate: _birthDate!,
      gender: _gender,
      weightKg: weight,
      heightCm: height,
      conditions: {..._activeConditions},
    );
    final ok = await widget.vm.createProfile(draft);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      _showError(widget.vm.saveError ?? 'No se pudo crear el perfil');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceSecondary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Agregar niño'),
      ),
      body: ListenableBuilder(
        listenable: widget.vm,
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const SectionHeader('Información personal'),
                const SizedBox(height: 10),
                PersonalInfoForm(
                  firstNameCtrl: _firstNameCtrl,
                  lastNameCtrl: _lastNameCtrl,
                  weightCtrl: _weightCtrl,
                  heightCtrl: _heightCtrl,
                  gender: _gender,
                  onGenderChanged: (g) => setState(() => _gender = g),
                  birthDateLabel: _birthDate == null
                      ? ''
                      : ChildProfile.birthDateLabelFor(_birthDate!),
                  onPickBirthDate: _pickBirthDate,
                ),
                const SizedBox(height: 24),
                const SectionHeader('Condiciones preexistentes'),
                const SizedBox(height: 10),
                ConditionsGrid(
                  conditions: widget.conditions,
                  active: _activeConditions,
                  onToggle: _toggleCondition,
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: PrimaryButton(
                    label: 'Guardar',
                    onPressed: _onSave,
                    isLoading: widget.vm.isSaving,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
