class DeviceStatus {
  final String name;
  final String deviceCode;
  final bool online;
  final int? batteryLevel;
  final DateTime? lastSeenAt;

  const DeviceStatus({
    required this.name,
    required this.deviceCode,
    required this.online,
    this.batteryLevel,
    this.lastSeenAt,
  });
}