import '../models/daily_forecast.dart';
import '../models/pollutant_data.dart';
import '../models/weather_data.dart';
import 'pollutant_thresholds.dart';

/// Pure translation from the backend `GET /weather/current` payload into the
/// flat [WeatherData] UI model. Total by design: any missing/malformed field
/// yields `null` rather than throwing, so partial data still renders (with
/// placeholders) instead of erroring out. No HTTP, no Firebase.
class WeatherMapper {
  static WeatherData fromApi(Map<String, dynamic> json) {
    final location = json['location'] as Map<String, dynamic>?;
    final current = json['current'] as Map<String, dynamic>?;
    final airQuality = json['airQuality'] as Map<String, dynamic>?;

    final aqi = _toInt(airQuality?['aqi']);

    return WeatherData(
      temperature: _toDouble(current?['temperature']),
      feelsLike: _toDouble(current?['apparentTemperature']),
      condition: current?['condition'] as String?,
      humidity: _toInt(current?['humidity']),
      windSpeed: _toDouble(current?['windSpeed']),
      windDirection: current?['windDirection']?.toString(),
      altitude: _toInt(location?['altitude']),
      uvIndex: _toInt(current?['uvIndex']),
      aqi: aqi,
      aqiStatus: airQuality?['label'] as String?,
      aqiMessage: _aqiMessage(aqi),
      pollutants: _pollutants(airQuality),
      pressure: _toDouble(current?['pressure']),
      visibility: _toDouble(current?['visibility']),
      sunrise: _sunTime(json, 'sunrise'),
      sunset: _sunTime(json, 'sunset'),
      rainProbability: _toInt(
        current?['precipitationProbability'] ?? current?['rainProbability'],
      ),
      weekForecast: _weekForecast(json),
    );
  }

  static List<PollutantData> _pollutants(Map<String, dynamic>? airQuality) {
    return [
      _pollutant('PM2.5', 'pm2_5', airQuality?['pm2_5']),
      _pollutant('PM10', 'pm10', airQuality?['pm10']),
      _pollutant('O₃', 'ozone', airQuality?['ozone']),
      _pollutant('NO₂', 'no2', airQuality?['no2']),
    ];
  }

  static PollutantData _pollutant(String name, String key, Object? raw) {
    final value = _toDouble(raw);
    final thresholds = PollutantThresholds.forKey(key);
    return PollutantData(
      name: name,
      value: value,
      unit: 'µg/m³',
      status: (value != null && thresholds != null)
          ? thresholds.statusFor(value)
          : null,
      progress: (value != null && thresholds != null)
          ? thresholds.progressFor(value)
          : null,
    );
  }

  // ── Weekly forecast ─────────────────────────────────────────────────────────

  static List<DailyForecast> _weekForecast(Map<String, dynamic> json) {
    // Try common API response shapes: forecast.daily, daily, weekly, forecastDaily
    final raw = (json['forecast'] as Map<String, dynamic>?)?['daily'] ??
        json['daily'] ??
        json['weekly'] ??
        json['forecastDaily'];
    if (raw == null) return [];
    final list = raw as List?;
    if (list == null) return [];
    return list
        .take(7)
        .whereType<Map<String, dynamic>>()
        .map(_dailyForecast)
        .toList();
  }

  static DailyForecast _dailyForecast(Map<String, dynamic> map) {
    final dateStr = map['date'] as String? ?? map['day'] as String?;
    return DailyForecast(
      dayName: _dayAbbrev(dateStr),
      maxTemp: _toDouble(
        map['maxTemp'] ?? map['temperatureMax'] ?? map['high'] ?? map['tempMax'],
      ),
      minTemp: _toDouble(
        map['minTemp'] ?? map['temperatureMin'] ?? map['low'] ?? map['tempMin'],
      ),
      condition: map['condition'] as String? ?? map['weather'] as String?,
      rainProbability: _toInt(
        map['precipitationProbability'] ??
            map['rainProbability'] ??
            map['precipitation'],
      ),
    );
  }

  static String _dayAbbrev(String? dateStr) {
    if (dateStr == null) return '—';
    try {
      final parts = dateStr.split('-');
      if (parts.length == 3) {
        final dt = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
        const days = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
        return days[dt.weekday - 1];
      }
    } catch (_) {}
    return dateStr.length >= 3 ? dateStr.substring(0, 3) : dateStr;
  }

  // ── AQI message ─────────────────────────────────────────────────────────────

  static String? _aqiMessage(int? aqi) {
    if (aqi == null) return null;
    if (aqi <= 50) {
      return 'Calidad del aire satisfactoria. Ideal para actividades al aire libre.';
    }
    if (aqi <= 100) {
      return 'Personas sensibles pueden verse afectadas. Considera limitar la exposición prolongada al aire libre.';
    }
    if (aqi <= 150) {
      return 'Grupos sensibles pueden experimentar efectos. Reduce la actividad física intensa al aire libre.';
    }
    if (aqi <= 200) {
      return 'Toda la población puede verse afectada. Evita el ejercicio prolongado al aire libre.';
    }
    if (aqi <= 300) {
      return 'Alerta de salud: efectos graves para todos. Permanece en interiores si es posible.';
    }
    return 'Emergencia sanitaria. Evita salir y mantén puertas y ventanas cerradas.';
  }

  /// Tries multiple common API locations for sunrise/sunset.
  /// Handles: current object, top-level string, OpenWeatherMap sys Unix ts,
  /// Open-Meteo daily arrays, daily object arrays, WeatherAPI astro objects.
  static String? _sunTime(Map<String, dynamic> json, String field) {
    final current = json['current'] as Map<String, dynamic>?;

    // 1. current.sunrise / current.sunset (may be ISO: "2026-06-12T05:58")
    final fromCurrent = current?[field];
    if (fromCurrent is String) {
      return fromCurrent.contains('T')
          ? fromCurrent.split('T').last.substring(0, 5)
          : fromCurrent;
    }

    // 2. top-level string
    final topLevel = json[field];
    if (topLevel is String) return topLevel;

    // 3. sys.sunrise (OpenWeatherMap — Unix timestamp)
    final sys = json['sys'] as Map<String, dynamic>?;
    if (sys != null) {
      final ts = sys[field];
      if (ts is int) return _unixToHHMM(ts);
      if (ts is String) return ts;
    }

    // 4. daily as Map with arrays: {"sunrise": ["2024-01-01T06:15", ...]}
    //    (Open-Meteo style)
    final rawForecast = json['forecast'] as Map<String, dynamic>?;
    final dailyMap = (json['daily'] is Map ? json['daily'] : null)
            as Map<String, dynamic>? ??
        (rawForecast?['daily'] is Map
            ? rawForecast!['daily']
            : null) as Map<String, dynamic>?;
    if (dailyMap != null) {
      final arr = dailyMap[field];
      if (arr is List && arr.isNotEmpty) {
        final first = arr.first;
        if (first is String) {
          // ISO datetime → extract HH:mm
          if (first.contains('T')) {
            return first.split('T').last.substring(0, 5);
          }
          return first;
        }
        if (first is int) return _unixToHHMM(first);
      }
    }

    // 5. daily as List of objects: [{"sunrise": "06:15", ...}]
    final dailyList = (json['daily'] is List ? json['daily'] : null) as List? ??
        (rawForecast?['daily'] is List ? rawForecast!['daily'] : null)
            as List? ??
        rawForecast?['forecastday'] as List?;
    if (dailyList != null && dailyList.isNotEmpty) {
      final first = dailyList.first as Map<String, dynamic>?;
      if (first != null) {
        final direct = first[field];
        if (direct is String) return direct;
        if (direct is int) return _unixToHHMM(direct);
        // WeatherAPI: forecastday[0].astro.sunrise
        final astro = first['astro'] as Map<String, dynamic>?;
        if (astro != null) {
          final v = astro[field];
          if (v is String) return v;
        }
      }
    }

    return null;
  }

  static String _unixToHHMM(int unixSeconds) {
    final dt =
        DateTime.fromMillisecondsSinceEpoch(unixSeconds * 1000, isUtc: false);
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  static double? _toDouble(Object? x) => (x as num?)?.toDouble();
  static int? _toInt(Object? x) => (x as num?)?.toInt();
}
