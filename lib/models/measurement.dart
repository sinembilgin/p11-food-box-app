class Measurement {
  final double temperature; // °C
  final double humidity; // %
  final DateTime timestamp;
  final String? status; // "fresh", "risk", "spoiled" (null if not provided)
  final double? estimatedDays;

  const Measurement({
    required this.temperature,
    required this.humidity,
    required this.timestamp,
    this.status,
    this.estimatedDays,
  });
}
