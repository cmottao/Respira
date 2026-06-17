import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'child_tabs.dart';

class ProfileHero extends StatelessWidget {
  final List<String> childNames;
  final int selectedIndex;
  final ValueChanged<int> onSelectChild;
  final VoidCallback onAddChild;
  final VoidCallback onLogout;

  const ProfileHero({
    super.key,
    required this.childNames,
    required this.selectedIndex,
    required this.onSelectChild,
    required this.onAddChild,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
          stops: [0.0, 0.65, 1.0],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Mis Niños',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onLogout,
                    icon: const Icon(Icons.logout, color: Colors.white),
                    tooltip: 'Cerrar sesión',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ChildTabs(
                names: childNames,
                selectedIndex: selectedIndex,
                onSelectChild: onSelectChild,
                onAddChild: onAddChild,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
