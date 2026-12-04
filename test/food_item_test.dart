import 'package:flutter_test/flutter_test.dart';
import 'package:food_box/models/food_item.dart';

void main() {
  test('FoodItem.fromJson parses complete payload', () {
    final item = FoodItem.fromJson({
      'id': 42,
      'name': 'Yogurt',
      'category': 'Dairy',
      'quantity': 500,
      'quantityUnit': 'g',
      'status': 'Fresh',
      'freshnessStatus': 'Fresh',
      'estimatedRemainingDays': 4.6,
      'expectedExpirationAt': '2026-12-09T12:00:00.000Z',
      'notes': 'Chilled',
    });
    expect(item.id, '42');
    expect(item.estimatedRemainingDays, 5);
    expect(item.expectedExpirationAt, isNotNull);
    expect(item.isClosed, isFalse);
  });
  test('FoodItem.fromJson applies defaults and isClosed', () {
    final empty = FoodItem.fromJson({});
    expect(empty.id, '');
    expect(empty.name, 'Item');
    expect(empty.quantity, 0.0);
    expect(empty.isClosed, isTrue);
    final consumed = FoodItem.fromJson({'status': 'Consumed', 'quantity': 200});
    expect(consumed.isClosed, isTrue);
  });
}
