import 'dart:io';

import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_typography.dart';
import 'package:app/shared/widgets/respira_text.dart';
import 'package:app/core/utils/date_format.dart';
import '../models/consultation.dart';
import 'risk_badge.dart';

class ConsultationCard extends StatefulWidget {
  final Consultation consultation;
  final VoidCallback onTap;
  final String? photoPath;

  const ConsultationCard({
    super.key,
    required this.consultation,
    required this.onTap,
    this.photoPath,
  });

  @override
  State<ConsultationCard> createState() => _ConsultationCardState();
}

class _ConsultationCardState extends State<ConsultationCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _press = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.consultation;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press.forward(),
        onTapUp: (_) {
          _press.reverse();
          widget.onTap();
        },
        onTapCancel: () => _press.reverse(),
        child: AnimatedBuilder(
          animation: _press,
          builder: (context, child) => Transform.scale(
            scale: 1.0 - (_press.value * 0.015),
            child: child,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x10000000),
                  blurRadius: 12,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Coloured patient header ─────────────────────
                  _CardHeader(consultation: c, photoPath: widget.photoPath),
                  // ── White body ──────────────────────────────────
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      14,
                      10,
                      14,
                      (_isHovered && c.isActive) ? 8 : 13,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.possibleCondition ?? 'Sin diagnóstico aún',
                          style: AppTypography.body(
                            size: 13,
                            color: c.possibleCondition == null
                                ? AppColors.textMuted
                                : AppColors.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 12,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              formatShortDateTime(c.lastUpdate),
                              style: AppTypography.body(
                                size: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // ── Hover-activated action plan ─────────────────
                  if (c.isActive)
                    AnimatedSize(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      child: _isHovered
                          ? _ActionPlan(consultation: c)
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Coloured header band ────────────────────────────────────────────────────

class _CardHeader extends StatelessWidget {
  final Consultation consultation;
  final String? photoPath;

  const _CardHeader({required this.consultation, this.photoPath});

  @override
  Widget build(BuildContext context) {
    final c = consultation;
    final accent = _accentColor(c);
    final bg = _headerBg(c);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      color: bg,
      child: Row(
        children: [
          _ChildAvatar(name: c.childFullName, accentColor: accent, photoPath: photoPath),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              c.childFullName.isEmpty ? 'Paciente' : c.childFullName,
              style: AppTypography.display(
                size: 14,
                weight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          if (c.isClosed)
            StatusBadge(status: c.status)
          else
            RiskDot(level: c.riskLevel),
        ],
      ),
    );
  }

  static Color _accentColor(Consultation c) {
    if (c.isClosed) return AppColors.textMuted;
    switch (c.riskLevel) {
      case RiskLevel.low:
        return AppColors.semanticGood;
      case RiskLevel.medium:
        return AppColors.semanticWarn;
      case RiskLevel.high:
        return AppColors.semanticDanger;
      case RiskLevel.unknown:
        return AppColors.primary;
    }
  }

  static Color _headerBg(Consultation c) {
    if (c.isClosed) return AppColors.surfaceSecondary;
    switch (c.riskLevel) {
      case RiskLevel.low:
        return AppColors.semanticGood.withValues(alpha: 0.10);
      case RiskLevel.medium:
        return AppColors.semanticWarn.withValues(alpha: 0.12);
      case RiskLevel.high:
        return AppColors.semanticDanger.withValues(alpha: 0.10);
      case RiskLevel.unknown:
        return AppColors.primary.withValues(alpha: 0.06);
    }
  }
}

// ─── Child avatar ────────────────────────────────────────────────────────────

class _ChildAvatar extends StatelessWidget {
  final String name;
  final Color accentColor;
  final String? photoPath;

  const _ChildAvatar({
    required this.name,
    required this.accentColor,
    this.photoPath,
  });

  static String _initials(String name) {
    final parts = name.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: photoPath != null
          ? ClipOval(
              child: Image.file(
                File(photoPath!),
                width: 38,
                height: 38,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    _Initials(text: _initials(name), color: accentColor),
              ),
            )
          : _Initials(text: _initials(name), color: accentColor),
    );
  }
}

class _Initials extends StatelessWidget {
  final String text;
  final Color color;

  const _Initials({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        style: AppTypography.display(
          size: 14,
          weight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

// ─── Action plan panel ────────────────────────────────────────────────────────

class _ActionPlan extends StatelessWidget {
  final Consultation consultation;

  const _ActionPlan({required this.consultation});

  @override
  Widget build(BuildContext context) {
    final recs = consultation.recommendations;
    final color = _cardAccentColor(consultation.riskLevel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(height: 1, color: AppColors.divider, indent: 14, endIndent: 14),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 3,
                    height: 12,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'PLAN DE ACCIÓN',
                    style: AppTypography.body(
                      size: 10,
                      weight: FontWeight.w700,
                      color: AppColors.textMuted,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              if (recs.isEmpty)
                Text.rich(
                  TextSpan(
                    style: AppTypography.body(
                      size: 12,
                      color: AppColors.textMuted,
                      height: 1.4,
                    ),
                    children: [
                      respiraSpan(size: 12, color: AppColors.textMuted),
                      const TextSpan(
                        text: ' aún no ha generado recomendaciones. Abre la consulta para continuar.',
                      ),
                    ],
                  ),
                )
              else
                ...recs.take(3).map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 5, right: 8),
                              child: Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                r,
                                style: AppTypography.body(
                                  size: 12,
                                  color: AppColors.textPrimary,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              if (recs.length > 3) ...[
                const SizedBox(height: 2),
                Text(
                  '+${recs.length - 3} más — abre la consulta',
                  style: AppTypography.body(
                    size: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static Color _cardAccentColor(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return AppColors.semanticGood;
      case RiskLevel.medium:
        return AppColors.semanticWarn;
      case RiskLevel.high:
        return AppColors.semanticDanger;
      case RiskLevel.unknown:
        return AppColors.primary;
    }
  }
}
