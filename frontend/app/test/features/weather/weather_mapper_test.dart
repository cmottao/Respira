import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/weather/models/pollutant_data.dart';
import 'package:app/features/weather/models/weather_data.dart';
import 'package:app/features/weather/services/weather_mapper.dart';

Map<String, dynamic> sampleJson({
  Map<String, dynamic>? location,
  Map<String, dynamic>? current,
  Map<String, dynamic>? airQuality,
}) {
  return {
    'location': location ??
        {
          'city': 'Bogotá',
          'country': 'Colombia',
          'latitude': 4.61,
          'longitude': -74.08,
          'altitude': 2600,
        },
    'current': current ??
        {
          'temperature': 13.4,
          'apparentTemperature': 11.0,
          'humidity': 78,
          'condition': 'Nublado con lluvia',
          'windSpeed': 12.0,
          'uvIndex': 0,
          'pressure': 743.0,
          'visibility': 8.0,
        },
    'airQuality': airQuality ??
        {
          'aqi': 87,
          'label': 'Moderada',
          'pm2_5': 28.0,
          'pm10': 45.0,
          'ozone': 42.0,
          'no2': 38.0,
        },
    'alerts': [
      {'type': 'rain', 'message': 'Lluvia esperada'}
    ],
  };
}

PollutantData byName(WeatherData data, String name) =>
    data.pollutants.firstWhere((p) => p.name == name);

void main() {
  group('WeatherMapper.fromApi - field mapping', () {
    test('maps all scalar fields from the nested payload', () {
      final data = WeatherMapper.fromApi(sampleJson());

      expect(data.temperature, 13.4);
      expect(data.feelsLike, 11.0); // apparentTemperature
      expect(data.condition, 'Nublado con lluvia');
      expect(data.humidity, 78);
      expect(data.windSpeed, 12.0);
      expect(data.altitude, 2600); // location.altitude
      expect(data.uvIndex, 0); // 0 is a valid value, not missing
      expect(data.aqi, 87);
      expect(data.aqiStatus, 'Moderada');
      expect(data.pressure, 743.0);
      expect(data.visibility, 8.0);
    });

    test('coerces integers to doubles where the model expects double', () {
      final data = WeatherMapper.fromApi(
        sampleJson(current: {'temperature': 13, 'windSpeed': 12}),
      );
      expect(data.temperature, 13.0);
      expect(data.windSpeed, 12.0);
    });

    test('builds exactly four pollutants in fixed order with units', () {
      final data = WeatherMapper.fromApi(sampleJson());
      expect(data.pollutants.map((p) => p.name).toList(),
          ['PM2.5', 'PM10', 'O₃', 'NO₂']);
      expect(data.pollutants.every((p) => p.unit == 'µg/m³'), isTrue);
    });
  });

  group('pollutant status/progress boundaries (EPA, pm2_5)', () {
    PollutantData pm(double value) => byName(
          WeatherMapper.fromApi(
            sampleJson(airQuality: {'pm2_5': value, 'aqi': 50}),
          ),
          'PM2.5',
        );

    test('value on the good upper bound is good', () {
      expect(pm(12.0).status, PollutantStatus.good);
    });

    test('just above good is moderate', () {
      expect(pm(12.1).status, PollutantStatus.moderate);
    });

    test('value on the moderate upper bound is moderate', () {
      expect(pm(35.4).status, PollutantStatus.moderate);
    });

    test('just above moderate is bad', () {
      expect(pm(35.5).status, PollutantStatus.bad);
    });

    test('progress clamps to 1.0 for out-of-range high readings', () {
      expect(pm(9999.0).progress, 1.0);
    });

    test('progress is value / scaleMax within range', () {
      expect(pm(27.7).progress, closeTo(0.5, 0.0001)); // 27.7 / 55.4
    });
  });

  group('aqiMessage synthesis', () {
    String? msgFor(int aqi) =>
        WeatherMapper.fromApi(sampleJson(airQuality: {'aqi': aqi})).aqiMessage;

    test('each AQI bucket yields a distinct non-empty message', () {
      final messages = [40, 87, 130, 180, 250, 350].map(msgFor).toList();
      expect(messages.every((m) => m != null && m.isNotEmpty), isTrue);
      expect(messages.toSet().length, messages.length); // all distinct
    });

    test('very high AQI (350) falls back rather than returning null', () {
      expect(msgFor(350), isNotNull);
    });
  });

  group('null tolerance (never throws on shape)', () {
    test('missing current.pressure yields null pressure', () {
      final data = WeatherMapper.fromApi(
        sampleJson(current: {'temperature': 13.0}),
      );
      expect(data.pressure, isNull);
      expect(data.temperature, 13.0);
    });

    test('missing condition yields null condition without throwing', () {
      final data = WeatherMapper.fromApi(
        sampleJson(current: {'temperature': 13.0}),
      );
      expect(data.condition, isNull);
    });

    test('missing airQuality yields null aqi/status/message and null-valued pollutants', () {
      final json = sampleJson()..remove('airQuality');
      final data = WeatherMapper.fromApi(json);

      expect(data.aqi, isNull);
      expect(data.aqiStatus, isNull);
      expect(data.aqiMessage, isNull);
      expect(data.pollutants.length, 4);
      expect(data.pollutants.every((p) => p.value == null), isTrue);
      expect(data.pollutants.every((p) => p.status == null), isTrue);
      expect(data.pollutants.every((p) => p.progress == null), isTrue);
    });

    test('empty payload produces all-null WeatherData with four null pollutants', () {
      final data = WeatherMapper.fromApi(const {});

      expect(data.temperature, isNull);
      expect(data.feelsLike, isNull);
      expect(data.condition, isNull);
      expect(data.humidity, isNull);
      expect(data.windSpeed, isNull);
      expect(data.altitude, isNull);
      expect(data.uvIndex, isNull);
      expect(data.aqi, isNull);
      expect(data.aqiStatus, isNull);
      expect(data.aqiMessage, isNull);
      expect(data.pressure, isNull);
      expect(data.visibility, isNull);
      expect(data.pollutants.length, 4);
      expect(data.pollutants.every((p) => p.value == null), isTrue);
    });
  });
}
