import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';
import 'package:app/features/weather/screens/weather_screen.dart';
import 'package:app/features/map/screens/map_screen.dart';
import 'package:app/features/consultations/screens/consultations_screen.dart';
import 'package:app/features/profile/screens/profile_screen.dart';
import 'package:app/shared/widgets/bottom_nav_bar.dart';

class HomeShell extends StatefulWidget {
  final AuthController controller;

  const HomeShell({super.key, required this.controller});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      WeatherScreen(authController: widget.controller),
      MapScreen(authController: widget.controller),
      ConsultationsScreen(authController: widget.controller),
      ProfileScreen(authController: widget.controller),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  final String label;
  const _PlaceholderScreen({required this.label});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceSecondary,
      body: Center(
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
