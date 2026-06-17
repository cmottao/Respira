import 'daily_forecast.dart';
import 'pollutant_data.dart';

class WeatherData {
  final double? temperature;
  final double? feelsLike;
  final String? condition;
  final int? humidity;         // %
  final double? windSpeed;     // km/h
  final String? windDirection; // e.g. "NNE"
  final int? altitude;         // m
  final int? uvIndex;
  final int? aqi;
  final String? aqiStatus;     // "Buena" | "Moderada" | "No saludable" | "Peligrosa"
  final String? aqiMessage;
  final List<PollutantData> pollutants;
  final double? pressure;      // hPa
  final double? visibility;    // km
  final String? sunrise;       // e.g. "06:15" or "6:15 AM"
  final String? sunset;        // e.g. "18:48" or "6:48 PM"
  final int? rainProbability;  // 0-100 %
  final List<DailyForecast> weekForecast;

  const WeatherData({
    required this.temperature,
    required this.feelsLike,
    required this.condition,
    required this.humidity,
    required this.windSpeed,
    required this.windDirection,
    required this.altitude,
    required this.uvIndex,
    required this.aqi,
    required this.aqiStatus,
    required this.aqiMessage,
    required this.pollutants,
    required this.pressure,
    required this.visibility,
    required this.sunrise,
    required this.sunset,
    required this.rainProbability,
    required this.weekForecast,
  });
}
