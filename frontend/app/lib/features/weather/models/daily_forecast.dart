class DailyForecast {
  final String dayName;
  final double? maxTemp;
  final double? minTemp;
  final String? condition;
  final int? rainProbability;

  const DailyForecast({
    required this.dayName,
    required this.maxTemp,
    required this.minTemp,
    required this.condition,
    required this.rainProbability,
  });
}
