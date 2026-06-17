import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/features/auth/screens/signup_screen.dart';
import 'package:app/shared/widgets/respira_text.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';
import 'package:app/features/auth/widgets/auth_field.dart';
import 'package:app/shared/widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  final AuthController controller;

  const LoginScreen({super.key, required this.controller});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late final AnimationController _enterCtrl;
  late final Animation<double> _panelAnim;
  late final Animation<double> _formAnim;

  bool _isLoading = false;

  static const _ease = Cubic(0.23, 1, 0.32, 1);

  @override
  void initState() {
    super.initState();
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
    _emailController.dispose();
    _passwordController.dispose();
    _enterCtrl.dispose();
    super.dispose();
  }

  Future<void> _onLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    await widget.controller.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (widget.controller.status == AuthStatus.authenticated) {
      Navigator.of(context).pop();
    } else {
      final error = widget.controller.takeError();
      if (error != null) _showError(error);
    }
  }

  Future<void> _onGoogleTap() async {
    setState(() => _isLoading = true);
    await widget.controller.signInWithGoogle();
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (widget.controller.status == AuthStatus.authenticated) {
      Navigator.of(context).pop();
    } else {
      final error = widget.controller.takeError();
      if (error != null && error.isNotEmpty) _showError(error);
    }
  }

  void _onSignupTap() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SignupScreen(controller: widget.controller),
      ),
    );
  }

  Future<void> _onForgotPasswordTap() async {
    final email = _emailController.text.trim();
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(email)) {
      _showError('Ingresa tu correo para recuperar la contraseña');
      return;
    }
    try {
      await widget.controller.resetPassword(email: email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Te enviamos un correo para restablecer tu contraseña'),
        ),
      );
    } catch (_) {
      if (mounted) _showError('No se pudo enviar el correo de recuperación');
    }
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
                  'Bienvenido de nuevo',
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
                  'Ingresa tus datos para continuar',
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
            child: _buildBrandPanel(
              headline: 'Bienvenido\nde nuevo.',
              subtitle:
                  'Monitorea la calidad del aire y protege\nla salud respiratoria de tu familia.',
            ),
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
                    'Iniciar sesión',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Ingresa tus datos para continuar',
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

  // ── Shared brand panel (desktop) ──────────────────────────────────────────

  Widget _buildBrandPanel({
    required String headline,
    required String subtitle,
  }) {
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
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: _buildBackButton(),
                    ),
                  ],
                ),
                const Spacer(),
                _buildBrandMark(iconSize: 44, fontSize: 24),
                const SizedBox(height: 32),
                Text(
                  headline,
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -1.4,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white.withValues(alpha: 0.60),
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 40),
                ..._featureBullets(),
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
            hint: '••••••••',
            icon: Icons.lock_outline,
            controller: _passwordController,
            obscureText: true,
            showToggle: true,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _onLogin(),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Ingresa tu contraseña';
              return null;
            },
          ),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: _onForgotPasswordTap,
              child: const Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: Text(
                  '¿Olvidaste tu contraseña?',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
          PrimaryButton(
            label: 'Iniciar sesión',
            onPressed: _onLogin,
            isLoading: _isLoading,
          ),
          const SizedBox(height: 22),
          _buildDivider(),
          const SizedBox(height: 22),
          _buildGoogleButton(),
          const SizedBox(height: 28),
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
          child: Icon(Icons.air_rounded, color: Colors.white, size: iconSize * 0.52),
        ),
        const SizedBox(width: 10),
        Text.rich(respiraSpan(size: fontSize)),
      ],
    );
  }

  List<Widget> _featureBullets() {
    const items = [
      (Icons.air_rounded, 'Calidad del aire en tiempo real'),
      (Icons.local_hospital_outlined, 'Hospitales y clínicas cercanas'),
      (Icons.psychology_outlined, 'Asistente IA de salud'),
      (Icons.child_care_outlined, 'Perfil médico por cada hijo'),
    ];
    return items
        .map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 13),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(item.$1, color: Colors.white, size: 15),
                ),
                const SizedBox(width: 12),
                Text(
                  item.$2,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
        )
        .toList();
  }

  Widget _buildDivider() {
    return const Row(
      children: [
        Expanded(child: Divider(color: Color(0xFFE8E8EA), height: 1)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'O continúa con',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFFBBBBBB),
            ),
          ),
        ),
        Expanded(child: Divider(color: Color(0xFFE8E8EA), height: 1)),
      ],
    );
  }

  Widget _buildGoogleButton() {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _onGoogleTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8E8EA), width: 1.5),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _GoogleG(size: 20),
              SizedBox(width: 10),
              Text(
                'Continuar con Google',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF444444),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          '¿No tienes cuenta? ',
          style: TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        GestureDetector(
          onTap: _onSignupTap,
          child: const Text(
            'Regístrate',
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

class _GoogleG extends StatelessWidget {
  final double size;
  const _GoogleG({this.size = 22});

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/icons/google_logo.png',
        width: size,
        height: size,
      );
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
