import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/features/auth/services/auth_service.dart';
import 'package:app/features/auth/services/backend_auth_service.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';
import 'package:app/features/auth/widgets/auth_gate.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'features/profile/services/profile_photo_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    ProfilePhotoService.init(),
  ]);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthController _authController;

  @override
  void initState() {
    super.initState();
    _authController = AuthController(AuthService(), BackendAuthService());
  }

  @override
  void dispose() {
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Respira',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.surfaceSecondary,
      ),
      debugShowCheckedModeBanner: false,
      home: AuthGate(controller: _authController),
    );
  }
}
