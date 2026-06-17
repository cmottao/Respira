import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_typography.dart';
import '../models/consultation.dart';

/// Small pill badge. Shared base for [RiskBadge] and [StatusBadge].
class _Badge extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const _Badge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
    );
  }
}

/// Colour-only risk indicator — a filled circle in the semantic risk colour
/// with a soft glow. Communicates severity through colour alone, no text label.
/// [RiskLevel.unknown] renders nothing (zero-size).
class RiskDot extends StatelessWidget {
  final RiskLevel level;

  const RiskDot({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    if (level == RiskLevel.unknown) return const SizedBox.shrink();
    final color = _semanticColor(level);
    return Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.45),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }

  static Color _semanticColor(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return AppColors.semanticGood;
      case RiskLevel.medium:
        return AppColors.semanticWarn;
      case RiskLevel.high:
        return AppColors.semanticDanger;
      case RiskLevel.unknown:
        return Colors.transparent;
    }
  }
}

/// Larger coloured pill used in the chat summary card where the risk level
/// deserves more visual weight. Colour fills the background; no text label.
class RiskColorBar extends StatelessWidget {
  final RiskLevel level;

  const RiskColorBar({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    if (level == RiskLevel.unknown) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surfaceSecondary,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.divider, width: 0.5),
        ),
        child: Text(
          'Sin evaluar',
          style: AppTypography.body(
            size: 11,
            weight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      );
    }
    final color = RiskDot._semanticColor(level);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        level.label,
        style: AppTypography.body(
          size: 11,
          weight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Colour-coded risk pill with text label. Kept for backward compatibility
/// but new UI should prefer [RiskDot] or [RiskColorBar].
class RiskBadge extends StatelessWidget {
  final RiskLevel level;

  const RiskBadge({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = _colors(level);
    return _Badge(label: level.label, background: bg, foreground: fg);
  }

  static (Color, Color) _colors(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return (AppColors.badgeGoodBg, AppColors.badgeGoodFg);
      case RiskLevel.medium:
        return (AppColors.badgeModerateBg, AppColors.badgeModerateFg);
      case RiskLevel.high:
        return (AppColors.badgeBadBg, AppColors.badgeBadFg);
      case RiskLevel.unknown:
        return (AppColors.surfaceSecondary, AppColors.textMuted);
    }
  }
}

/// "Cerrada" pill shown on closed consultations.
class StatusBadge extends StatelessWidget {
  final ConsultationStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final isClosed = status == ConsultationStatus.closed;
    return _Badge(
      label: isClosed ? 'Cerrada' : 'Activa',
      background:
          isClosed ? AppColors.surfaceSecondary : AppColors.badgeGoodBg,
      foreground: isClosed ? AppColors.textMuted : AppColors.badgeGoodFg,
    );
  }
}
