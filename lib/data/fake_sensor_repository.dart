import 'dart:math';
import '../models/alert_item.dart';
import '../models/device_status.dart';
import '../models/food_category_item.dart';
import '../models/food_item.dart';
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
  Future<void> markAlertAsRead(int id) async {}

  @override
  Future<void> markAllAlertsAsRead() async {}

  @override
  Future<DeviceStatus> getDeviceStatus() async => DeviceStatus(
        name: 'Smart Food Box',
        deviceCode: 'box-01',
        online: true,
        batteryLevel: 92,
        lastSeenAt: DateTime.now(),
      );

  final List<FoodItem> _items = [
    FoodItem(
      id: '11111111-1111-1111-1111-111111111111',
      name: 'Organic Milk',
      category: 'Dairy Products',
      quantity: 1000,
      quantityUnit: 'ml',
      status: 'Fresh',
      freshnessStatus: 'Fresh',
      estimatedRemainingDays: 5,
    ),
    FoodItem(
      id: '11111111-1111-1111-1111-111111111112',
      name: 'Chicken Breast',
      category: 'Meat, Poultry & Fish',
      quantity: 500,
      quantityUnit: 'g',
      status: 'Fresh',
      freshnessStatus: 'Risk',
      estimatedRemainingDays: 1,
    ),
  ];

  @override
  Future<List<FoodItem>> getItems() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return List<FoodItem>.from(_items);
  }

  @override
  Future<void> consumeItem(String itemId, double quantity) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final idx = _items.indexWhere((i) => i.id == itemId);
    if (idx == -1) return;
    final cur = _items[idx];
    final rem = (cur.quantity - quantity).clamp(0.0, double.infinity);
    _items[idx] = FoodItem(
      id: cur.id,
      name: cur.name,
      category: cur.category,
      quantity: rem,
      quantityUnit: cur.quantityUnit,
      status: rem <= 0 ? 'Consumed' : cur.status,
      freshnessStatus: cur.freshnessStatus,
      estimatedRemainingDays: cur.estimatedRemainingDays,
      expectedExpirationAt: cur.expectedExpirationAt,
      notes: cur.notes,
    );
  }

  @override
  Future<void> wasteItem(String itemId, double quantity, String reason) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final idx = _items.indexWhere((i) => i.id == itemId);
    if (idx == -1) return;
    final cur = _items[idx];
    final rem = (cur.quantity - quantity).clamp(0.0, double.infinity);
    _items[idx] = FoodItem(
      id: cur.id,
      name: cur.name,
      category: cur.category,
      quantity: rem,
      quantityUnit: cur.quantityUnit,
      status: rem <= 0 ? 'Spoiled' : cur.status,
      freshnessStatus: rem <= 0 ? 'Spoiled' : cur.freshnessStatus,
      estimatedRemainingDays: rem <= 0 ? 0 : cur.estimatedRemainingDays,
      expectedExpirationAt: cur.expectedExpirationAt,
      notes: cur.notes,
    );
  }
  
  static const List<FoodCategoryItem> _fakeCategories = [
    FoodCategoryItem(
      id: '55555555-5555-5555-5555-555555555551',
      name: 'Dairy Products',
      defaultShelfLifeDays: 7,
      minSafeTemp: 1.0,
      maxSafeTemp: 4.0,
      minSafeRh: 80.0,
      maxSafeRh: 85.0,
    ),
    FoodCategoryItem(
      id: '55555555-5555-5555-5555-555555555552',
      name: 'Meat, Poultry & Fish',
      defaultShelfLifeDays: 4,
      minSafeTemp: 0.0,
      maxSafeTemp: 2.0,
      minSafeRh: 85.0,
      maxSafeRh: 90.0,
    ),
    FoodCategoryItem(
      id: '55555555-5555-5555-5555-555555555553',
      name: 'Fresh Fruits & Vegetables',
      defaultShelfLifeDays: 7,
      minSafeTemp: 2.0,
      maxSafeTemp: 6.0,
      minSafeRh: 85.0,
      maxSafeRh: 95.0,
    ),
    FoodCategoryItem(
      id: '55555555-5555-5555-5555-555555555554',
      name: 'Grains, Rice & Seeds (Dry)',
      defaultShelfLifeDays: 180,
      minSafeTemp: 0.0,
      maxSafeTemp: 15.0,
      minSafeRh: 50.0,
      maxSafeRh: 65.0,
    ),
    FoodCategoryItem(
      id: '55555555-5555-5555-5555-555555555555',
      name: 'Cooked Leftovers',
      defaultShelfLifeDays: 3,
      minSafeTemp: 0.0,
      maxSafeTemp: 4.0,
      minSafeRh: 80.0,
      maxSafeRh: 90.0,
    ),
  ];

  @override
  Future<List<FoodCategoryItem>> getCategories() async {
    await Future.delayed(const Duration(milliseconds: 120));
    return _fakeCategories;
  }

  @override
  Future<void> addItem({
    required String categoryId,
    required String name,
    required double quantity,
    required String quantityUnit,
    required DateTime expectedExpirationAt,
    String? notes,
  }) async {
    await Future.delayed(const Duration(milliseconds: 180));
    final catName = _fakeCategories
        .firstWhere(
          (c) => c.id == categoryId,
          orElse: () => _fakeCategories.first,
        )
        .name;
    final remDays = expectedExpirationAt
        .difference(DateTime.now())
        .inDays
        .clamp(0, 999);
    _items.insert(
      0,
      FoodItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name.trim(),
        category: catName,
        quantity: quantity,
        quantityUnit: quantityUnit,
        status: 'Fresh',
        freshnessStatus: remDays <= 0
            ? 'Spoiled'
            : remDays <= 2
                ? 'Risk'
                : 'Fresh',
        estimatedRemainingDays: remDays,
        expectedExpirationAt: expectedExpirationAt,
        notes: notes,
      ),
    );
  }

  @override
  void dispose() {}
}
