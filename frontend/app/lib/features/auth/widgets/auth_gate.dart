import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/features/auth/screens/landing_screen.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';
import 'package:app/features/home/screens/home_shell.dart';

/// Listens to [AuthController] and shows the home shell only once both
/// Firebase and the backend have confirmed the user; otherwise the landing
/// screen (or a spinner while a session is being resolved).
class AuthGate extends StatelessWidget {
  final AuthController controller;

  const AuthGate({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        switch (controller.status) {
          case AuthStatus.unknown:
          case AuthStatus.authenticating:
            return const Scaffold(
              backgroundColor: AppColors.shellBackground,
              body: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            );
          case AuthStatus.authenticated:
            return HomeShell(controller: controller);
          case AuthStatus.unauthenticated:
            return LandingScreen(controller: controller);
        }
      },
    );
  }
}
