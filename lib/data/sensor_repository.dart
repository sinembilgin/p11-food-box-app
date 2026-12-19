import '../models/alert_item.dart';
import '../models/device_status.dart';
import '../models/food_category_item.dart';
import '../models/food_item.dart';
import '../models/measurement.dart';
import 'api_config.dart';
import 'api_sensor_repository.dart';
import 'fake_sensor_repository.dart';

abstract class SensorRepository {
  Future<Measurement> getLatest();
  Future<List<Measurement>> getLast24Hours();
  Future<List<AlertItem>> getAlerts();
  Future<void> markAlertAsRead(int id);
  Future<void> markAllAlertsAsRead();
  Future<DeviceStatus> getDeviceStatus();
  Future<List<FoodItem>> getItems();
  Future<List<FoodCategoryItem>> getCategories();
  Future<void> addItem({
    required String categoryId,
    required String name,
    required double quantity,
    required String quantityUnit,
    required DateTime expectedExpirationAt,
    String? notes,
  });
  Future<void> consumeItem(String itemId, double quantity);
  Future<void> wasteItem(String itemId, double quantity, String reason);
  void dispose() {}
}

/// The whole app uses this single instance.
final SensorRepository sensorRepository =
    ApiConfig.useFakeData ? FakeSensorRepository() : ApiSensorRepository();
