class DeviceStatus {
  final String name;
  final String deviceCode;
  final bool online;
  final int? batteryLevel;
  final DateTime? lastSeenAt;
  final bool? isLidOpen;
  final double? weightGrams;

  const DeviceStatus({
    required this.name,
    required this.deviceCode,
    required this.online,
    this.batteryLevel,
    this.lastSeenAt,
    this.isLidOpen,
    this.weightGrams,
  });
}
