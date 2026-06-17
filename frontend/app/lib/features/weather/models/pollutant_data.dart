enum PollutantStatus { good, moderate, bad }

class PollutantData {
  final String name;
  final double? value;
  final String unit;
  final PollutantStatus? status;
  final double? progress; // 0.0–1.0

  const PollutantData({
    required this.name,
    required this.value,
    required this.unit,
    required this.status,
    required this.progress,
  });
}
