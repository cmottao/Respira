import 'dart:math';

import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_typography.dart';
import '../models/weather_data.dart';

/// Three-panel atmospheric card: wind speed | sunrise/sunset | humidity arc.
class AtmosphericGrid extends StatefulWidget {
  final WeatherData data;

  const AtmosphericGrid({super.key, required this.data});

  @override
  State<AtmosphericGrid> createState() => _AtmosphericGridState();
}

class _AtmosphericGridState extends State<AtmosphericGrid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _arcCtrl;
  late final Animation<double> _arcAnim;

  @override
  void initState() {
    super.initState();
    _arcCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _arcAnim = CurvedAnimation(
      parent: _arcCtrl,
      curve: const Cubic(0.23, 1, 0.32, 1),
    );
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _arcCtrl.forward();
    });
  }

  @override
  void dispose() {
    _arcCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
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
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _WindPanel(windSpeed: widget.data.windSpeed),
              ),
              Container(width: 1, color: AppColors.cardBorder),
              Expanded(
                child: _SunPanel(
                  sunrise: widget.data.sunrise,
                  sunset: widget.data.sunset,
                ),
              ),
              Container(width: 1, color: AppColors.cardBorder),
              Expanded(
                child: _HumidityPanel(
                  humidity: widget.data.humidity,
                  arcAnim: _arcAnim,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Wind panel — just the big km/h number ────────────────────────────────────

class _WindPanel extends StatelessWidget {
  final double? windSpeed;

  const _WindPanel({required this.windSpeed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 18),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _PanelLabel('VIENTO'),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                windSpeed?.toStringAsFixed(0) ?? '—',
                style: AppTypography.mono(
                  size: 36,
                  weight: FontWeight.w400,
                  letterSpacing: -1,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'km/h',
                style: AppTypography.body(
                  size: 11,
                  weight: FontWeight.w500,
                  color: AppColors.textMutedCool,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Sun panel — sunrise and sunset rows ───────────────────────────────────────

class _SunPanel extends StatelessWidget {
  final String? sunrise;
  final String? sunset;

  const _SunPanel({required this.sunrise, required this.sunset});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 18),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelLabel('SOL'),
          const SizedBox(height: 14),
          _SunRow(
            icon: Icons.wb_sunny_rounded,
            iconColor: AppColors.sunGold,
            time: sunrise ?? '—',
            label: 'Amanecer',
          ),
          const SizedBox(height: 12),
          _SunRow(
            icon: Icons.nightlight_round,
            iconColor: AppColors.textMutedCool,
            time: sunset ?? '—',
            label: 'Atardecer',
          ),
        ],
      ),
    );
  }
}

class _SunRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String time;
  final String label;

  const _SunRow({
    required this.icon,
    required this.iconColor,
    required this.time,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 16),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              time,
              style: AppTypography.mono(
                size: 14,
                weight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              label,
              style: AppTypography.body(
                size: 9,
                color: AppColors.textMutedCool,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Humidity panel ────────────────────────────────────────────────────────────

class _HumidityPanel extends StatelessWidget {
  final int? humidity;
  final Animation<double> arcAnim;

  const _HumidityPanel({required this.humidity, required this.arcAnim});

  double get _humProgress => ((humidity ?? 0) / 100).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelLabel('HUMEDAD'),
          const SizedBox(height: 8),
          Center(
            child: SizedBox(
              width: 80,
              height: 80,
              child: AnimatedBuilder(
                animation: arcAnim,
                builder: (_, _) => CustomPaint(
                  painter: _ArcGaugePainter(
                    progress: _humProgress * arcAnim.value,
                    color: AppColors.humidity,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          humidity?.toString() ?? '—',
                          style: AppTypography.mono(
                            size: 18,
                            weight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '%',
                          style: AppTypography.mono(
                            size: 10,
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
          ),
          const SizedBox(height: 8),
          Text(
            'Humedad relativa',
            style: AppTypography.body(
              size: 10,
              color: AppColors.textMutedCool,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared label ──────────────────────────────────────────────────────────────

class _PanelLabel extends StatelessWidget {
  final String text;
  const _PanelLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.body(
        size: 9.5,
        weight: FontWeight.w700,
        letterSpacing: 0.4,
        color: AppColors.textMutedCool,
      ),
    );
  }
}

// ── Painters ──────────────────────────────────────────────────────────────────

class _ArcGaugePainter extends CustomPainter {
  final double progress;
  final Color color;

  const _ArcGaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - 5;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: 0.1)
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke,
    );

    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * progress,
        false,
        Paint()
          ..color = color
          ..strokeWidth = 5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_ArcGaugePainter old) =>
      old.progress != progress || old.color != color;
}
