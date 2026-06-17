import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_typography.dart';
import '../models/daily_forecast.dart';

/// Horizontal scroll strip of day chips showing condition icon, temperature
/// range bar (normalized against the week's min/max), and rain probability.
class WeeklyForecastStrip extends StatelessWidget {
  final List<DailyForecast> forecast;
  final bool isCelsius;

  const WeeklyForecastStrip({
    super.key,
    required this.forecast,
    required this.isCelsius,
  });

  double? get _weekRawMin => forecast
      .where((d) => d.minTemp != null)
      .map((d) => d.minTemp!)
      .fold<double?>(null, (prev, e) => prev == null ? e : math.min(prev, e));

  double? get _weekRawMax => forecast
      .where((d) => d.maxTemp != null)
      .map((d) => d.maxTemp!)
      .fold<double?>(null, (acc, e) => acc == null ? e : math.max(acc, e));

  @override
  Widget build(BuildContext context) {
    final weekMin = _weekRawMin;
    final weekMax = _weekRawMax;

    return SizedBox(
      height: 130,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: forecast.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) => _DayChip(
          data: forecast[i],
          isCelsius: isCelsius,
          weekMin: weekMin,
          weekMax: weekMax,
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  final DailyForecast data;
  final bool isCelsius;
  final double? weekMin;
  final double? weekMax;

  const _DayChip({
    required this.data,
    required this.isCelsius,
    required this.weekMin,
    required this.weekMax,
  });

  double? _convert(double? c) =>
      c == null ? null : isCelsius ? c : c * 9 / 5 + 32;

  /// Normalised 0..1 position of a temp within the week's range.
  double _norm(double temp, double min, double max) {
    if (max == min) return 0.5;
    return ((temp - min) / (max - min)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final maxTemp = _convert(data.maxTemp);
    final minTemp = _convert(data.minTemp);
    final icon = _iconForCondition(data.condition);
    final iconColor = _colorForCondition(data.condition);

    // Determine bar fill: fraction of the chip width between day min and max
    // relative to week min/max. Falls back to a neutral quarter-fill if missing.
    final wMin = weekMin;
    final wMax = weekMax;
    double barStart = 0.15;
    double barEnd = 0.85;
    if (wMin != null && wMax != null && data.minTemp != null && data.maxTemp != null) {
      barStart = _norm(data.minTemp!, wMin, wMax);
      barEnd = _norm(data.maxTemp!, wMin, wMax);
    }

    return Container(
      width: 84,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Day abbreviation
          Text(
            data.dayName,
            style: AppTypography.body(
              size: 10,
              weight: FontWeight.w600,
              color: AppColors.textMutedCool,
            ),
          ),
          const SizedBox(height: 6),
          // Condition icon
          Icon(icon, size: 22, color: iconColor),
          const SizedBox(height: 6),
          // High temperature
          Text(
            maxTemp != null ? '${maxTemp.toStringAsFixed(0)}°' : '—',
            style: AppTypography.mono(
              size: 14,
              weight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          // Temperature range bar
          _RangeBar(barStart: barStart, barEnd: barEnd),
          const SizedBox(height: 2),
          // Low temperature
          Text(
            minTemp != null ? '${minTemp.toStringAsFixed(0)}°' : '—',
            style: AppTypography.mono(
              size: 11,
              color: AppColors.textMutedCool,
            ),
          ),
          if (data.rainProbability != null) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.water_drop_outlined,
                  size: 8,
                  color: AppColors.humidity,
                ),
                const SizedBox(width: 2),
                Text(
                  '${data.rainProbability}%',
                  style: AppTypography.mono(
                    size: 9,
                    color: AppColors.humidity,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static IconData _iconForCondition(String? condition) {
    if (condition == null) { return Icons.wb_cloudy_outlined; }
    final c = condition.toLowerCase();
    if (c.contains('sol') ||
        c.contains('sun') ||
        c.contains('clear') ||
        c.contains('despej')) { return Icons.wb_sunny_rounded; }
    if (c.contains('lluvia') ||
        c.contains('rain') ||
        c.contains('llovizna') ||
        c.contains('drizzle')) { return Icons.water_drop_outlined; }
    if (c.contains('tormenta') ||
        c.contains('storm') ||
        c.contains('thunder')) { return Icons.thunderstorm_outlined; }
    if (c.contains('nieve') || c.contains('snow')) { return Icons.ac_unit_rounded; }
    if (c.contains('niebla') ||
        c.contains('fog') ||
        c.contains('neblina')) { return Icons.foggy; }
    return Icons.cloud_outlined;
  }

  static Color _colorForCondition(String? condition) {
    if (condition == null) { return AppColors.textMutedCool; }
    final c = condition.toLowerCase();
    if (c.contains('sol') ||
        c.contains('sun') ||
        c.contains('clear') ||
        c.contains('despej')) { return AppColors.sunGold; }
    if (c.contains('lluvia') || c.contains('rain')) { return AppColors.humidity; }
    if (c.contains('tormenta') || c.contains('storm')) {
      return AppColors.semanticDanger;
    }
    return AppColors.textMutedCool;
  }
}

/// Thin horizontal bar showing a day's temperature range within the week range.
/// [barStart] and [barEnd] are 0..1 fractions along the chip's full width.
class _RangeBar extends StatelessWidget {
  final double barStart;
  final double barEnd;

  const _RangeBar({required this.barStart, required this.barEnd});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final w = constraints.maxWidth;
        final left = w * barStart;
        final right = w * (1 - barEnd);
        return Container(
          height: 3,
          decoration: BoxDecoration(
            color: const Color(0xFFE8ECF0),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Padding(
            padding: EdgeInsets.only(left: left, right: right),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.humidity, AppColors.sunGold],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        );
      },
    );
  }
}
