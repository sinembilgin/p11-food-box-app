import 'dart:math';
import '../models/alert_item.dart';
import '../models/device_status.dart';
import '../models/measurement.dart';
import 'sensor_repository.dart';

class FakeSensorRepository implements SensorRepository {
  final _rand = Random();

  @override
  Future<Measurement> getLatest() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return Measurement(
      temperature: 3.5 + _rand.nextDouble() * 2,
      humidity: 60 + _rand.nextDouble() * 10,
      timestamp: DateTime.now(),
    );
  }

  @override
  Future<List<Measurement>> getLast24Hours() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final now = DateTime.now();
    return List.generate(48, (i) {
      return Measurement(
        temperature: 3.5 + _rand.nextDouble() * 2,
        humidity: 60 + _rand.nextDouble() * 10,
        timestamp: now.subtract(Duration(minutes: 30 * (47 - i))),
      );
    });
  }

  @override
  Future<List<AlertItem>> getAlerts() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final now = DateTime.now();
    return [
      AlertItem(
        id: 1,
        message: 'High temperature detected',
        severity: 'High',
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      AlertItem(
        id: 2,
        message: 'High humidity detected',
        severity: 'Medium',
        isRead: true,
        createdAt: now.subtract(const Duration(hours: 9)),
      ),
    ];
  }

  @override
  Future<DeviceStatus> getDeviceStatus() async => DeviceStatus(
        name: 'Smart Food Box',
        deviceCode: 'box-01',
        online: true,
        batteryLevel: 92,
        lastSeenAt: DateTime.now(),
      );
}
