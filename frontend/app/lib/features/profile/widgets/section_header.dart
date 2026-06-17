import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';

/// A small purple section title used between form groups on the profile and
/// add-child screens (e.g. "Información personal", "Condiciones preexistentes").
class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
