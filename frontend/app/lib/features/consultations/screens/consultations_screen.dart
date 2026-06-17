import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_typography.dart';
import 'package:app/shared/widgets/respira_text.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';
import 'package:app/features/profile/services/profile_photo_service.dart';
import 'package:app/features/profile/services/profile_service.dart';
import 'package:app/shared/widgets/error_view.dart';
import 'package:app/shared/widgets/loading_placeholder.dart';
import '../models/consultation.dart';
import '../services/consultation_service.dart';
import '../viewmodels/consultations_viewmodel.dart';
import '../widgets/child_picker_sheet.dart';
import '../widgets/consultation_card.dart';
import 'consultation_chat_screen.dart';

const _kDoctorBg = 'assets/images/doctor_bg.jpg';

class ConsultationsScreen extends StatefulWidget {
  final AuthController authController;

  const ConsultationsScreen({super.key, required this.authController});

  @override
  State<ConsultationsScreen> createState() => _ConsultationsScreenState();
}

class _ConsultationsScreenState extends State<ConsultationsScreen> {
  late final ConsultationsViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = ConsultationsViewModel(
      ConsultationService(widget.authController),
      ProfileService(widget.authController),
    );
    _vm.load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _openChat(Consultation consultation) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ConsultationChatScreen(
          consultation: consultation,
          authController: widget.authController,
        ),
      ),
    );
    await _vm.refresh();
  }

  Future<void> _startNewConsultation() async {
    final created = await showChildPickerSheet(context, _vm);
    if (created != null && mounted) {
      await _openChat(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        if (_vm.isLoading) return const LoadingPlaceholder();
        if (_vm.hasError) {
          return ErrorView(
            message: _vm.errorMessage ?? 'Error desconocido',
            onRetry: _vm.load,
            icon: Icons.chat_bubble_outline,
          );
        }

        return Scaffold(
          backgroundColor: AppColors.surfaceSecondary,
          floatingActionButton: _ExpandableFab(
            onPressed: _startNewConsultation,
          ),
          body: Container(
            color: AppColors.primaryDark,
            child: SafeArea(
              child: RefreshIndicator(
                onRefresh: _vm.refresh,
                color: AppColors.primary,
                child: _vm.isEmpty ? _emptyView() : _buildList(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildList() {
    final active = _vm.active;
    final closed = _vm.closed;

    return Stack(
      children: [
        // Clean white base — prevents purple parent from tinting the image
        const Positioned.fill(
          child: ColoredBox(color: AppColors.surfaceSecondary),
        ),
        // Doctor image at very low opacity
        Positioned.fill(
          child: Opacity(
            opacity: 0.08,
            child: Image.asset(
              _kDoctorBg,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
        ),
        ListView(
          padding: EdgeInsets.zero,
          children: [
            _GradientHeader(activeCount: active.length, closedCount: closed.length),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (active.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const _SectionHeader('Consultas activas'),
                  const SizedBox(height: 10),
                  for (final c in active)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: ConsultationCard(
                        consultation: c,
                        onTap: () => _openChat(c),
                        photoPath: ProfilePhotoService.getPhotoPath(c.childId),
                      ),
                    ),
                  const SizedBox(height: 8),
                ],
                if (closed.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  const _SectionHeader('Historial'),
                  const SizedBox(height: 10),
                  for (final c in closed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: ConsultationCard(
                        consultation: c,
                        onTap: () => _openChat(c),
                        photoPath: ProfilePhotoService.getPhotoPath(c.childId),
                      ),
                    ),
                ],
                const SizedBox(height: 88),
              ],
            ),
          ],
        ),
      ],
    );
  }

  /// Empty state: doctor image fills the whole body at very low opacity,
  /// content is centred on top. Pull-to-refresh still works.
  Widget _emptyView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            // ── Clean white base + doctor image ────────────────────
            const Positioned.fill(
              child: ColoredBox(color: AppColors.surfaceSecondary),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0.08,
                child: Image.asset(
                  _kDoctorBg,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
              ),
            ),
            // ── Scrollable content (needed for pull-to-refresh) ────
            SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _GradientHeader(activeCount: 0, closedCount: 0),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight:
                          constraints.maxHeight - _GradientHeader.height,
                    ),
                    child: const _EmptyContent(),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─── Gradient hero header ─────────────────────────────────────────────────────

class _GradientHeader extends StatelessWidget {
  final int activeCount;
  final int closedCount;

  static const double height = 118.0;

  const _GradientHeader({
    required this.activeCount,
    required this.closedCount,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = activeCount > 0
        ? '$activeCount activa${activeCount > 1 ? 's' : ''}'
            '  ·  $closedCount cerrada${closedCount != 1 ? 's' : ''}'
        : 'Seguimiento médico de tus niños';

    return SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          // Purple gradient base
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-0.42, -1.0),
                end: Alignment(0.42, 1.0),
                stops: [0.0, 0.60, 1.0],
                colors: [
                  AppColors.primaryDark,
                  AppColors.primary,
                  AppColors.primaryLight,
                ],
              ),
            ),
          ),
          // Decorative blobs
          Positioned(
            top: -30,
            right: -30,
            child: _Blob(size: 130, opacity: 0.07),
          ),
          Positioned(
            bottom: -20,
            left: -20,
            child: _Blob(size: 80, opacity: 0.04),
          ),
          // Text content
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Consultas',
                  style: AppTypography.display(
                    size: 26,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: AppTypography.body(
                    size: 13,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final double size;
  final double opacity;

  const _Blob({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: opacity),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

// ─── Section headers ──────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Text(
        title.toUpperCase(),
        style: AppTypography.body(
          size: 11,
          weight: FontWeight.w700,
          color: AppColors.textMuted,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

// ─── Empty state content ──────────────────────────────────────────────────────

class _EmptyContent extends StatelessWidget {
  const _EmptyContent();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 64),
          Text(
            'Aún no hay consultas',
            style: AppTypography.display(
              size: 22,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              style: AppTypography.body(
                size: 14,
                color: AppColors.textMuted,
                height: 1.55,
              ),
              children: [
                const TextSpan(text: 'Habla con '),
                respiraSpan(size: 14, color: AppColors.textMuted),
                const TextSpan(
                  text: ' sobre los síntomas de tu hijo y recibe un plan de acción personalizado.',
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.add_circle_outline_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 7),
                Text(
                  'Toca el botón + para comenzar',
                  style: AppTypography.body(
                    size: 13,
                    weight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Expandable FAB ───────────────────────────────────────────────────────────
// Shows only the + icon by default. On hover (desktop) it expands to reveal
// the label. On mobile, a long-press expands then fires; a tap fires directly.

class _ExpandableFab extends StatefulWidget {
  final VoidCallback onPressed;
  const _ExpandableFab({required this.onPressed});

  @override
  State<_ExpandableFab> createState() => _ExpandableFabState();
}

class _ExpandableFabState extends State<_ExpandableFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _expand;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _expand = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _open()  { _ctrl.forward(); }
  void _close() { _ctrl.reverse(); }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _open(),
      onExit:  (_) => _close(),
      child: GestureDetector(
        onTap: widget.onPressed,
        onLongPress: _open,
        onLongPressUp: () {
          _close();
          widget.onPressed();
        },
        child: AnimatedBuilder(
          animation: _expand,
          builder: (_, _) {
            return Container(
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_rounded, color: Colors.white, size: 22),
                  ClipRect(
                    child: Align(
                      widthFactor: _expand.value,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(width: 8),
                          Text(
                            'Nueva consulta',
                            style: AppTypography.body(
                              size: 14,
                              weight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
