import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_typography.dart';
import '../models/consultation.dart';
import 'risk_badge.dart';

/// Collapsible assessment card pinned at the top of the chat screen.
///
/// The collapsed header is tinted with the consultation's risk colour so the
/// parent never sees a plain-white anchor at the top. The expanded body stays
/// white for readability.
class ConsultationSummaryCard extends StatefulWidget {
  final Consultation consultation;
  final bool initiallyExpanded;

  const ConsultationSummaryCard({
    super.key,
    required this.consultation,
    this.initiallyExpanded = false,
  });

  @override
  State<ConsultationSummaryCard> createState() =>
      _ConsultationSummaryCardState();
}

class _ConsultationSummaryCardState extends State<ConsultationSummaryCard> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.consultation;
    final hasAssessment = c.hasAssessment;
    final headerBg = _riskTint(c.riskLevel);
    final accentColor = _accentColor(c.riskLevel);

    return GestureDetector(
      onTap: hasAssessment ? () => setState(() => _expanded = !_expanded) : null,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 12,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Coloured header — always visible ─────────────
              Container(
                width: double.infinity,
                color: headerBg,
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: 17,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.possibleCondition ?? 'Sin diagnóstico aún',
                            style: AppTypography.display(
                              size: 14,
                              weight: FontWeight.w700,
                              color: c.possibleCondition == null
                                  ? AppColors.textMuted
                                  : AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (hasAssessment)
                            Text(
                              _expanded
                                  ? 'Ocultar evaluación'
                                  : 'Ver evaluación',
                              style: AppTypography.body(
                                size: 11,
                                weight: FontWeight.w600,
                                color: accentColor,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    RiskColorBar(level: c.riskLevel),
                    if (hasAssessment) ...[
                      const SizedBox(width: 6),
                      AnimatedRotation(
                        turns: _expanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: accentColor.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // ── Expandable white body ─────────────────────────
              AnimatedSize(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                child: _expanded && hasAssessment
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Divider(
                            height: 1,
                            color: accentColor.withValues(alpha: 0.15),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (c.symptoms.isNotEmpty) ...[
                                  _FieldLabel('Síntomas', accentColor),
                                  const SizedBox(height: 8),
                                  _Chips(
                                    items: c.symptoms,
                                    accentColor: accentColor,
                                  ),
                                  const SizedBox(height: 14),
                                ],
                                if (c.recommendations.isNotEmpty) ...[
                                  _FieldLabel('Recomendaciones', accentColor),
                                  const SizedBox(height: 8),
                                  _Bullets(
                                    items: c.recommendations,
                                    accentColor: accentColor,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Very light background tint for the card header.
  static Color _riskTint(RiskLevel level) {
    switch (level) {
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

  /// Accent colour for icons, borders, and label text inside the card.
  static Color _accentColor(RiskLevel level) {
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

class _FieldLabel extends StatelessWidget {
  final String text;
  final Color accentColor;

  const _FieldLabel(this.text, this.accentColor);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTypography.body(
        size: 10,
        weight: FontWeight.w700,
        color: AppColors.textMuted,
        letterSpacing: 0.6,
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  final List<String> items;
  final Color accentColor;

  const _Chips({required this.items, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: items
          .map(
            (s) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.2),
                  width: 0.5,
                ),
              ),
              child: Text(
                s,
                style: AppTypography.body(
                  size: 12,
                  weight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _Bullets extends StatelessWidget {
  final List<String> items;
  final Color accentColor;

  const _Bullets({required this.items, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7, right: 8),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      r,
                      style: AppTypography.body(
                        size: 13,
                        color: AppColors.textPrimary,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
