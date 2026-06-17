import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';
import 'package:app/shared/widgets/respira_text.dart';
import 'package:app/features/auth/widgets/auth_field.dart';
import 'package:app/shared/widgets/primary_button.dart';

class SignupScreen extends StatefulWidget {
  final AuthController controller;

  const SignupScreen({super.key, required this.controller});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  late final AnimationController _enterCtrl;
  late final Animation<double> _panelAnim;
  late final Animation<double> _formAnim;

  bool _isLoading = false;

  static const _ease = Cubic(0.23, 1, 0.32, 1);

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()..onTap = _onTermsTap;
    _privacyRecognizer = TapGestureRecognizer()..onTap = _onPrivacyTap;

    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _panelAnim = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.0, 0.60, curve: _ease),
    );
    _formAnim = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.18, 1.0, curve: _ease),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _enterCtrl.value = 1.0;
      } else {
        _enterCtrl.forward();
      }
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    _enterCtrl.dispose();
    super.dispose();
  }

  void _onCreateAccount() {
    if (!_formKey.currentState!.validate()) return;
    _registerUser(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  Future<void> _registerUser({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    setState(() => _isLoading = true);

    await widget.controller.signUp(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (widget.controller.status == AuthStatus.authenticated) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      final error = widget.controller.takeError();
      if (error != null) _showError(error);
    }
  }

  void _onLoginTap() => Navigator.of(context).pop();

  void _onTermsTap() {
    // TODO: navigate to terms of use screen.
  }

  void _onPrivacyTap() {
    // TODO: navigate to privacy policy screen.
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.aqiVeryUnhealthy,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 700;
    return Scaffold(
      backgroundColor: AppColors.surfaceSecondary,
      body: AnimatedBuilder(
        animation: _enterCtrl,
        builder: (context, child) => isWide ? _buildWide() : _buildMobile(),
      ),
    );
  }

  // ── Mobile layout ─────────────────────────────────────────────────────────

  Widget _buildMobile() {
    return Column(
      children: [
        _FadeSlide(
          progress: _panelAnim.value,
          offsetY: -24,
          child: _buildMobileHeader(),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
            child: _FadeSlide(
              progress: _formAnim.value,
              offsetY: 24,
              child: _buildForm(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileHeader() {
    return Container(
      height: 220,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/landing_bg.jpg'),
          fit: BoxFit.cover,
          alignment: Alignment(-0.05, -0.2),
        ),
      ),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xBB070710), Color(0xDD120018)],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBackButton(),
                const Spacer(),
                _buildBrandMark(iconSize: 34, fontSize: 20),
                const SizedBox(height: 10),
                const Text(
                  'Crear cuenta',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.6,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Únete y protege la salud de tu familia',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.60),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Wide layout ───────────────────────────────────────────────────────────

  Widget _buildWide() {
    return Row(
      children: [
        Expanded(
          flex: 6,
          child: _FadeSlide(
            progress: _panelAnim.value,
            offsetY: 0,
            child: _buildBrandPanel(),
          ),
        ),
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(40, 60, 40, 40),
            child: _FadeSlide(
              progress: _formAnim.value,
              offsetY: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Crear cuenta',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Únete y protege la salud de tu familia',
                    style: TextStyle(fontSize: 14, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 32),
                  _buildForm(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBrandPanel() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/landing_bg.jpg',
          fit: BoxFit.cover,
          alignment: const Alignment(-0.1, 0),
        ),
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xAA0D0D1A), Color(0xE0150025)],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: _buildBackButton(),
                ),
                const Spacer(),
                _buildBrandMark(iconSize: 44, fontSize: 24),
                const SizedBox(height: 32),
                const Text(
                  'Tu familia,\nbien protegida.',
                  style: TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -1.4,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Crea tu cuenta y empieza a monitorear\nla calidad del aire para proteger la\nsalud respiratoria de tus hijos.',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white.withValues(alpha: 0.60),
                    height: 1.55,
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Shared form ───────────────────────────────────────────────────────────

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: AuthField(
                  label: 'Nombre',
                  hint: 'María',
                  icon: Icons.person_outline,
                  controller: _firstNameController,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa tu nombre';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AuthField(
                  label: 'Apellido',
                  hint: 'García',
                  icon: Icons.person_outline,
                  controller: _lastNameController,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa tu apellido';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          AuthField(
            label: 'Correo electrónico',
            hint: 'tu@email.com',
            icon: Icons.mail_outline,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (value) {
              final email = value?.trim() ?? '';
              if (email.isEmpty) return 'Ingresa tu correo';
              final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
              if (!emailRegex.hasMatch(email)) return 'Correo no válido';
              return null;
            },
          ),
          AuthField(
            label: 'Contraseña',
            hint: 'Mínimo 8 caracteres',
            icon: Icons.lock_outline,
            controller: _passwordController,
            obscureText: true,
            showToggle: true,
            textInputAction: TextInputAction.next,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Ingresa una contraseña';
              if (value.length < 8) return 'Mínimo 8 caracteres';
              return null;
            },
          ),
          AuthField(
            label: 'Confirmar contraseña',
            hint: 'Repite tu contraseña',
            icon: Icons.lock_outline,
            controller: _confirmPasswordController,
            obscureText: true,
            showToggle: true,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _onCreateAccount(),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Confirma tu contraseña';
              if (value != _passwordController.text) {
                return 'Las contraseñas no coinciden';
              }
              return null;
            },
          ),
          const SizedBox(height: 6),
          PrimaryButton(
            label: 'Crear cuenta',
            onPressed: _onCreateAccount,
            isLoading: _isLoading,
          ),
          const SizedBox(height: 16),
          _buildTerms(),
          const SizedBox(height: 24),
          _buildSwitchRow(),
        ],
      ),
    );
  }

  // ── Subcomponents ─────────────────────────────────────────────────────────

  Widget _buildBackButton() {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: Colors.white,
          size: 15,
        ),
      ),
    );
  }

  Widget _buildBrandMark({required double iconSize, required double fontSize}) {
    return Row(
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(iconSize * 0.28),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.45),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(
            Icons.air_rounded,
            color: Colors.white,
            size: iconSize * 0.52,
          ),
        ),
        const SizedBox(width: 10),
        Text.rich(respiraSpan(size: fontSize)),
      ],
    );
  }

  Widget _buildTerms() {
    const baseStyle = TextStyle(
      fontSize: 10,
      height: 1.5,
      color: Color(0xFFBBBBBB),
    );
    final linkStyle = baseStyle.copyWith(color: AppColors.primary);

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          const TextSpan(text: 'Al registrarte aceptas nuestros '),
          TextSpan(
            text: 'Términos de uso',
            style: linkStyle,
            recognizer: _termsRecognizer,
          ),
          const TextSpan(text: ' y '),
          TextSpan(
            text: 'Política de privacidad',
            style: linkStyle,
            recognizer: _privacyRecognizer,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildSwitchRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          '¿Ya tienes cuenta? ',
          style: TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        GestureDetector(
          onTap: _onLoginTap,
          child: const Text(
            'Inicia sesión',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _FadeSlide extends StatelessWidget {
  final double progress;
  final double offsetY;
  final Widget child;

  const _FadeSlide({
    required this.progress,
    required this.offsetY,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: progress.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, offsetY * (1 - progress)),
        child: child,
      ),
    );
  }
}
