import 'package:flutter_test/flutter_test.dart';
import 'package:food_box/models/food_item.dart';

void main() {
group('FoodItem.fromJson', () {
test('parses valid json fields and types accurately', () {
  final item = FoodItem.fromJson({
    'id': 42,
    'name': 'Sut',
    'category': 'Dairy',
    'quantity': 500,
    'quantityUnit': 'ml',
    'status': 'Fresh',
    'freshnessStatus': 'Fresh',
    'estimatedRemainingDays': 4,
    'expectedExpirationAt': '2026-12-10T12:00:00Z',
    'notes': 'Keep cold',
  });

  expect(item.id, '42');
  expect(item.name, 'Sut');
  expect(item.category, 'Dairy');
  expect(item.quantity, 500.0);
  expect(item.quantityUnit, 'ml');
  expect(item.status, 'Fresh');
  expect(item.freshnessStatus, 'Fresh');
  expect(item.estimatedRemainingDays, 4);
  expect(item.expectedExpirationAt, isNotNull);
  expect(item.notes, 'Keep cold');
  expect(item.isClosed, isFalse);
});

test('handles string numbers, missing fields, and invalid dates safely', () {
  final item = FoodItem.fromJson({
    'quantity': '250.5',
    'estimatedRemainingDays': '3',
    'expectedExpirationAt': 'invalid-date',
    'status': 'Consumed',
  });

  expect(item.id, '');
  expect(item.name, 'Item');
  expect(item.category, 'General');
  expect(item.quantity, 250.5);
  expect(item.quantityUnit, 'g');
  expect(item.estimatedRemainingDays, 3);
  expect(item.expectedExpirationAt, isNull);
  expect(item.isClosed, isTrue);
});

test('marks item closed when quantity is zero or negative', () {
  final zeroQty = FoodItem.fromJson({'quantity': 0, 'status': 'Fresh'});
  final negQty = FoodItem.fromJson({'quantity': -1, 'status': 'Fresh'});

  expect(zeroQty.isClosed, isTrue);
  expect(negQty.isClosed, isTrue);
});
});
}
