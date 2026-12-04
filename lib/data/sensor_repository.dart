import '../models/alert_item.dart';
import '../models/device_status.dart';
import '../models/measurement.dart';
import 'api_config.dart';
import 'api_sensor_repository.dart';
import 'fake_sensor_repository.dart';

abstract class SensorRepository {
  Future<Measurement> getLatest();
  Future<List<Measurement>> getLast24Hours();
  Future<List<AlertItem>> getAlerts();
  Future<DeviceStatus> getDeviceStatus();
}

/// The whole app uses this single instance.
final SensorRepository sensorRepository =
    ApiConfig.useFakeData ? FakeSensorRepository() : ApiSensorRepository();
