import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/shared/widgets/respira_text.dart';
import 'package:app/features/auth/screens/login_screen.dart';
import 'package:app/features/auth/screens/signup_screen.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';

class LandingScreen extends StatefulWidget {
  final AuthController controller;

  const LandingScreen({super.key, required this.controller});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _enterCtrl;
  late final AnimationController _bgCtrl;

  // Panel slides up + fades in
  late final Animation<double> _panelAnim;
  // Content inside panel staggered after panel arrives
  late final Animation<double> _contentAnim;
  // Chat demo enters slightly after main content
  late final Animation<double> _chatAnim;
  // Bg pan
  late final Animation<Alignment> _bgPanAnim;

  static const _ease = Cubic(0.23, 1, 0.32, 1);

  @override
  void initState() {
    super.initState();

    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );

    _panelAnim = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.0, 0.55, curve: _ease),
    );
    _contentAnim = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.22, 0.80, curve: _ease),
    );
    _chatAnim = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.38, 0.96, curve: _ease),
    );
    _bgPanAnim = Tween<Alignment>(
      begin: const Alignment(-0.07, -0.07),
      end: const Alignment(0.07, 0.07),
    ).animate(CurvedAnimation(parent: _bgCtrl, curve: Curves.easeInOut));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _enterCtrl.value = 1.0;
        _bgCtrl.value = 0.5;
      } else {
        _enterCtrl.forward();
        _bgCtrl.forward();
      }
    });
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    _bgCtrl.dispose();
    super.dispose();
  }

  void _onLogin() =>
      Navigator.of(context).push(_authRoute(LoginScreen(controller: widget.controller)));

  void _onSignup() =>
      Navigator.of(context).push(_authRoute(SignupScreen(controller: widget.controller)));

  static Route<void> _authRoute(Widget screen) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => screen,
      transitionsBuilder: (context, anim, secondaryAnimation, child) {
        final slide = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
            .animate(CurvedAnimation(parent: anim, curve: const Cubic(0.23, 1, 0.32, 1)));
        return FadeTransition(
          opacity: anim,
          child: SlideTransition(position: slide, child: child),
        );
      },
      transitionDuration: const Duration(milliseconds: 440),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge([_enterCtrl, _bgCtrl]),
        builder: (context, child) => _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 680;

    return Stack(
      fit: StackFit.expand,
      children: [
        // ── Background image with subtle pan ──────────────────────────────
        Image.asset(
          'assets/images/landing_bg.jpg',
          fit: BoxFit.cover,
          alignment: _bgPanAnim.value,
        ),

        // ── Blur layer ────────────────────────────────────────────────────
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: const SizedBox.expand(),
        ),

        // ── Dark atmospheric overlay ──────────────────────────────────────
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xC8050510), Color(0xE2100022)],
            ),
          ),
        ),

        // ── Floating panel ────────────────────────────────────────────────
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 40 : 18,
              vertical: isWide ? 36 : 20,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isWide ? 900 : 420,
                  maxHeight: isWide ? 560 : double.infinity,
                ),
                child: Opacity(
                  opacity: _panelAnim.value.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, 36 * (1 - _panelAnim.value)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF0C0018).withValues(alpha: 0.80),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.09),
                              width: 1,
                            ),
                          ),
                          child: isWide
                              ? _buildWideContent()
                              : _buildMobileContent(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Wide layout: branding left + chat demo right ───────────────────────

  Widget _buildWideContent() {
    return Row(
      children: [
        Expanded(
          flex: 54,
          child: _buildBrandSide(),
        ),
        VerticalDivider(
          width: 1,
          thickness: 1,
          color: Colors.white.withValues(alpha: 0.07),
        ),
        Expanded(
          flex: 46,
          child: Opacity(
            opacity: _chatAnim.value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, 20 * (1 - _chatAnim.value)),
              child: _buildChatDemo(),
            ),
          ),
        ),
      ],
    );
  }

  // ── Mobile layout: single column ──────────────────────────────────────

  Widget _buildMobileContent() {
    return SingleChildScrollView(child: _buildBrandSide());
  }

  // ── Brand / CTA side ──────────────────────────────────────────────────

  Widget _buildBrandSide() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(30, 30, 26, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Brand wordmark
          Opacity(
            opacity: _contentAnim.value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, 10 * (1 - _contentAnim.value)),
              child: _buildWordmark(),
            ),
          ),
          const SizedBox(height: 20),

          // Headline
          Opacity(
            opacity: _contentAnim.value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, 18 * (1 - _contentAnim.value)),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cuida el aire',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w300,
                      color: Colors.white,
                      letterSpacing: -1.6,
                      height: 1.02,
                    ),
                  ),
                  Text(
                    'que respiran.',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -1.6,
                      height: 1.02,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Subtitle
          Opacity(
            opacity: _contentAnim.value.clamp(0.0, 1.0),
            child: Text(
              'Monitorea la calidad del aire y protege\nla salud respiratoria de tu familia.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.white.withValues(alpha: 0.52),
                height: 1.6,
                letterSpacing: -0.1,
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Feature bullets
          Opacity(
            opacity: _contentAnim.value.clamp(0.0, 1.0),
            child: _buildFeatureBullets(),
          ),

          const SizedBox(height: 24),

          // CTAs
          Opacity(
            opacity: _contentAnim.value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, 12 * (1 - _contentAnim.value)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _LandingButton(
                    label: 'Iniciar sesión',
                    isPrimary: true,
                    onPressed: _onLogin,
                  ),
                  const SizedBox(height: 10),
                  _LandingButton(
                    label: 'Crear cuenta',
                    isPrimary: false,
                    onPressed: _onSignup,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordmark() {
    return Text.rich(respiraSpan(size: 46));
  }

  Widget _buildFeatureBullets() {
    const items = [
      (Icons.air_rounded, 'Calidad del aire en tiempo real'),
      (Icons.local_hospital_outlined, 'Hospitales y clínicas cercanas'),
      (Icons.psychology_outlined, 'Asistente IA de salud'),
    ];
    return Column(
      children: items
          .map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(item.$1, color: AppColors.primaryLight, size: 13),
                  const SizedBox(width: 9),
                  Text(
                    item.$2,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.60),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  // ── Chat demo side ────────────────────────────────────────────────────

  Widget _buildChatDemo() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Chat window
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.07),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  _buildChatHeader(),
                  Expanded(child: _buildChatMessages()),
                  _buildChatInput(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.25),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.psychology_outlined,
              color: AppColors.primaryLight,
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    respiraSpan(size: 12),
                    const TextSpan(
                      text: ' AI',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'Médico virtual · en línea',
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.white.withValues(alpha: 0.40),
                ),
              ),
            ],
          ),
          const Spacer(),
          Icon(
            Icons.more_horiz_rounded,
            size: 18,
            color: Colors.white.withValues(alpha: 0.28),
          ),
        ],
      ),
    );
  }

  Widget _buildChatMessages() {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AiBubble(
            text: '¡Hola! Soy tu asistente de salud respiratoria. ¿Cómo puedo ayudarte?',
          ),
          const SizedBox(height: 10),
          const _UserBubble(text: '¿Qué es el índice AQI?'),
          const SizedBox(height: 10),
          const _AiBubble(
            text:
                'El AQI mide la calidad del aire. 0–50 es bueno ✅, 51–100 moderado ⚠️. Sobre 150 puede afectar la salud respiratoria.',
          ),
          const Spacer(),
          // Typing indicator
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.psychology_outlined,
                  color: AppColors.primaryLight,
                  size: 13,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.07),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(10),
                    bottomLeft: Radius.circular(10),
                    bottomRight: Radius.circular(10),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ...List.generate(
                      3,
                      (i) => Padding(
                        padding: EdgeInsets.only(right: i < 2 ? 4 : 0),
                        child: Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.40),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChatInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 10, 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.09),
                  width: 1,
                ),
              ),
              child: Text(
                'Pregunta sobre el aire...',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.28),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.80),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(Icons.send_rounded, color: Colors.white, size: 14),
          ),
        ],
      ),
    );
  }
}

// ── Chat bubble components ────────────────────────────────────────────────────

class _AiBubble extends StatelessWidget {
  final String text;
  const _AiBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.22),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.psychology_outlined,
            color: AppColors.primaryLight,
            size: 12,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(10),
                bottomLeft: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.78),
                height: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _UserBubble extends StatelessWidget {
  final String text;
  const _UserBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.52),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
            bottomLeft: Radius.circular(10),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.white,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

// ── Landing CTA button ────────────────────────────────────────────────────────

class _LandingButton extends StatefulWidget {
  final String label;
  final bool isPrimary;
  final VoidCallback onPressed;

  const _LandingButton({
    required this.label,
    required this.isPrimary,
    required this.onPressed,
  });

  @override
  State<_LandingButton> createState() => _LandingButtonState();
}

class _LandingButtonState extends State<_LandingButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.968).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: widget.isPrimary
              ? BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.40),
                      blurRadius: 18,
                      offset: const Offset(0, 7),
                    ),
                  ],
                )
              : BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                    width: 1.5,
                  ),
                ),
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: widget.isPrimary
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.86),
              letterSpacing: -0.2,
            ),
          ),
        ),
      ),
    );
  }
}
