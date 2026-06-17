import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:app/core/constants/app_colors.dart';
import '../models/child_profile.dart';

class PersonalInfoForm extends StatelessWidget {
  final TextEditingController weightCtrl;
  final TextEditingController heightCtrl;
  final Gender gender;
  final ValueChanged<Gender> onGenderChanged;
  final String birthDateLabel;
  final VoidCallback onPickBirthDate;

  /// When both are non-null (the create flow), two name rows are rendered above
  /// the date/gender row. The edit flow omits them — names are not editable.
  final TextEditingController? firstNameCtrl;
  final TextEditingController? lastNameCtrl;

  const PersonalInfoForm({
    super.key,
    required this.weightCtrl,
    required this.heightCtrl,
    required this.gender,
    required this.onGenderChanged,
    required this.birthDateLabel,
    required this.onPickBirthDate,
    this.firstNameCtrl,
    this.lastNameCtrl,
  });

  @override
  Widget build(BuildContext context) {
    final showNames = firstNameCtrl != null && lastNameCtrl != null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          if (showNames) ...[
            _FormTextField(label: 'Nombres', controller: firstNameCtrl!),
            const SizedBox(height: 12),
            _FormTextField(label: 'Apellidos', controller: lastNameCtrl!),
            const SizedBox(height: 12),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _TappableField(
                  label: 'Fecha de nacimiento',
                  value: birthDateLabel,
                  onTap: onPickBirthDate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GenderDropdown(
                  gender: gender,
                  onChanged: onGenderChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _FormTextField(
                  label: 'Peso (kg)',
                  controller: weightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FormTextField(
                  label: 'Talla (cm)',
                  controller: heightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GenderDropdown extends StatelessWidget {
  final Gender gender;
  final ValueChanged<Gender> onChanged;

  const GenderDropdown({super.key, required this.gender, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FieldLabel('Género'),
        DropdownButtonFormField<Gender>(
          initialValue: gender,
          isExpanded: true,
          decoration: _fieldDecoration(),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          items: Gender.values
              .map((g) => DropdownMenuItem(value: g, child: Text(g.label)))
              .toList(),
          onChanged: (g) {
            if (g != null) onChanged(g);
          },
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
      ),
    );
  }
}

class _FormTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _FormTextField({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          decoration: _fieldDecoration(),
        ),
      ],
    );
  }
}

class _TappableField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _TappableField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: InputDecorator(
            decoration: _fieldDecoration(),
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

InputDecoration _fieldDecoration() {
  return InputDecoration(
    isDense: true,
    filled: true,
    fillColor: AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.divider),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.divider),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.primary),
    ),
  );
}
