import '../models/pollutant_data.dart';

/// Per-pollutant status + progress computation derived from US EPA category
/// breakpoints (O₃/NO₂ converted from ppb to µg/m³ and rounded). Bounds are
/// inclusive on the upper edge so a value exactly on a cutoff is deterministic.
class PollutantThresholds {
  final double goodMax;
  final double moderateMax;
  final double scaleMax;

  const PollutantThresholds({
    required this.goodMax,
    required this.moderateMax,
    required this.scaleMax,
  });

  static const Map<String, PollutantThresholds> _byKey = {
    'pm2_5': PollutantThresholds(goodMax: 12.0, moderateMax: 35.4, scaleMax: 55.4),
    'pm10': PollutantThresholds(goodMax: 54.0, moderateMax: 154.0, scaleMax: 254.0),
    'ozone': PollutantThresholds(goodMax: 100.0, moderateMax: 160.0, scaleMax: 200.0),
    'no2': PollutantThresholds(goodMax: 100.0, moderateMax: 190.0, scaleMax: 360.0),
  };

  PollutantStatus statusFor(double value) {
    if (value <= goodMax) return PollutantStatus.good;
    if (value <= moderateMax) return PollutantStatus.moderate;
    return PollutantStatus.bad;
  }

  double progressFor(double value) => (value / scaleMax).clamp(0.0, 1.0);

  static PollutantThresholds? forKey(String key) => _byKey[key];
}
