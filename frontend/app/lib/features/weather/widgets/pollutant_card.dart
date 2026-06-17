import 'dart:math';

import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_typography.dart';
import '../models/pollutant_data.dart';

/// Circular gauge card per pollutant — value in DM Mono, name in Nunito.
class PollutantCard extends StatefulWidget {
  final PollutantData data;
  final int index;

  const PollutantCard({super.key, required this.data, this.index = 0});

  @override
  State<PollutantCard> createState() => _PollutantCardState();
}

class _PollutantCardState extends State<PollutantCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _anim = CurvedAnimation(
      parent: _ctrl,
      curve: const Cubic(0.23, 1, 0.32, 1),
    );
    Future.delayed(
      Duration(milliseconds: 400 + widget.index * 110),
      () { if (mounted) _ctrl.forward(); },
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color get _gaugeColor {
    switch (widget.data.status) {
      case PollutantStatus.good:
        return AppColors.semanticGood;     // green
      case PollutantStatus.moderate:
        return AppColors.aqiTopEnd;        // warm orange
      case PollutantStatus.bad:
        return AppColors.semanticDanger;   // red
      case null:
        return AppColors.divider;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 16, 10, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 14,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: AnimatedBuilder(
              animation: _anim,
              builder: (_, _) => CustomPaint(
                painter: _GaugePainter(
                  progress: (widget.data.progress ?? 0) * _anim.value,
                  color: _gaugeColor,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.data.value?.toStringAsFixed(0) ?? '—',
                        style: AppTypography.mono(
                          size: 18,
                          weight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        widget.data.unit,
                        style: AppTypography.mono(
                          size: 8,
                          height: 1.3,
                          color: AppColors.textMutedCool,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            widget.data.name,
            style: AppTypography.display(
              size: 11,
              weight: FontWeight.w800,
              letterSpacing: -0.1,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double progress;
  final Color color;

  const _GaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - 5;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFEEF0F4)
        ..strokeWidth = 5.5
        ..style = PaintingStyle.stroke,
    );

    if (progress <= 0) return;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      Paint()
        ..color = color
        ..strokeWidth = 5.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.progress != progress || old.color != color;
}
