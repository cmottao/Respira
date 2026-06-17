import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_typography.dart';
import '../models/pollutant_data.dart';

/// Unified pollutant panel — a single card with animated horizontal bars for
/// each pollutant. Shows name | bar | value + unit | status badge per row.
/// Replaces the disconnected 2×2 circular meter grid.
class PollutantPanel extends StatefulWidget {
  final List<PollutantData> pollutants;

  /// Delay before the bar-fill animation starts.
  /// Pass a value ≥ the parent section's fade-in delay so bars fill
  /// as the section becomes visible rather than before it appears.
  final Duration startDelay;

  const PollutantPanel({
    super.key,
    required this.pollutants,
    this.startDelay = const Duration(milliseconds: 350),
  });

  @override
  State<PollutantPanel> createState() => _PollutantPanelState();
}

class _PollutantPanelState extends State<PollutantPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _anim = CurvedAnimation(
      parent: _ctrl,
      curve: const Cubic(0.23, 1, 0.32, 1),
    );
    Future.delayed(widget.startDelay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.pollutants.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 4),
        child: Column(
          children: [
            for (var i = 0; i < widget.pollutants.length; i++)
              _PollutantRow(
                data: widget.pollutants[i],
                anim: _anim,
                showDivider: i < widget.pollutants.length - 1,
              ),
          ],
        ),
      ),
    );
  }
}

class _PollutantRow extends StatelessWidget {
  final PollutantData data;
  final Animation<double> anim;
  final bool showDivider;

  const _PollutantRow({
    required this.data,
    required this.anim,
    required this.showDivider,
  });

  Color get _barColor => switch (data.status) {
        PollutantStatus.good => AppColors.semanticGood,
        PollutantStatus.moderate => AppColors.semanticWarn,
        PollutantStatus.bad => AppColors.semanticDanger,
        null => AppColors.divider,
      };

  (Color bg, Color fg, String label) get _badge => switch (data.status) {
        PollutantStatus.good => (
            AppColors.badgeGoodBg,
            AppColors.badgeGoodFg,
            'Bueno'
          ),
        PollutantStatus.moderate => (
            AppColors.badgeModerateBg,
            AppColors.badgeModerateFg,
            'Moderado'
          ),
        PollutantStatus.bad => (
            AppColors.badgeBadBg,
            AppColors.badgeBadFg,
            'Alto'
          ),
        null => (AppColors.surfaceSecondary, AppColors.textMutedCool, '—'),
      };

  @override
  Widget build(BuildContext context) {
    final b = _badge;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 52,
                child: Text(
                  data.name,
                  style: AppTypography.display(
                    size: 13,
                    weight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AnimatedBuilder(
                  animation: anim,
                  builder: (_, _) => _BarTrack(
                    progress: (data.progress ?? 0) * anim.value,
                    color: _barColor,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 66,
                child: RichText(
                  textAlign: TextAlign.right,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: data.value?.toStringAsFixed(1) ?? '—',
                        style: AppTypography.mono(
                          size: 14,
                          weight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      TextSpan(
                        text: '\n${data.unit}',
                        style: AppTypography.mono(
                          size: 9,
                          height: 1.6,
                          color: AppColors.textMutedCool,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: b.$1,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  b.$3,
                  style: AppTypography.display(
                    size: 10,
                    weight: FontWeight.w700,
                    color: b.$2,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider) Container(height: 1, color: AppColors.cardBorder),
      ],
    );
  }
}

class _BarTrack extends StatelessWidget {
  final double progress;
  final Color color;

  const _BarTrack({required this.progress, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 5,
      decoration: BoxDecoration(
        color: const Color(0xFFEEF0F4),
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}
