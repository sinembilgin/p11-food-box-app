import 'package:flutter_test/flutter_test.dart';
import 'package:food_box/logic/freshness_service.dart';
import 'package:food_box/models/measurement.dart';
Measurement m(double t, double h, {String? status, double? estimatedDays}) => Measurement(temperature: t, humidity: h, timestamp: DateTime(2026, 12, 1), status: status, estimatedDays: estimatedDays);
void main() {
  test('exact boundary temperature and humidity stay fresh', () {
    final r = FreshnessService.evaluate(m(4.0, 92), FoodCategory.meat);
    expect(r.status, FreshnessStatus.fresh);
    expect(r.days, 4);
  });
  test('dairy at 3 C and 82% is fresh', () {
    final r = FreshnessService.evaluate(m(3, 82), FoodCategory.dairy);
    expect(r.status, FreshnessStatus.fresh);
  });
  test('dairy above 4.5 C is risk and halves days', () {
    final r = FreshnessService.evaluate(m(5, 82), FoodCategory.dairy);
    expect(r.status, FreshnessStatus.risk);
    expect(r.days, 3.5);
  });
  test('meat above 4.0 C is risk', () {
    final r = FreshnessService.evaluate(m(4.5, 88), FoodCategory.meat);
    expect(r.status, FreshnessStatus.risk);
  });
  test('produce above 95% humidity is risk', () {
    final r = FreshnessService.evaluate(m(4, 97), FoodCategory.fruitVeg);
    expect(r.status, FreshnessStatus.risk);
  });
  test('produce below 83% humidity is risk', () {
    final r = FreshnessService.evaluate(m(4, 80), FoodCategory.fruitVeg);
    expect(r.status, FreshnessStatus.risk);
  });
  test('grains and leftovers use category base days', () {
    expect(FreshnessService.evaluate(m(18, 60), FoodCategory.grains).days, 180);
    expect(FreshnessService.evaluate(m(4, 85), FoodCategory.leftovers).days, 3);
  });
  test('backend spoiled status overrides rules and sets days to 0', () {
    final r = FreshnessService.evaluate(m(3, 82, status: 'spoiled'), FoodCategory.dairy);
    expect(r.status, FreshnessStatus.spoiled);
    expect(r.days, 0);
  });
  test('explicit estimatedDays takes precedence', () {
    final r = FreshnessService.evaluate(m(3, 82, estimatedDays: 2.5), FoodCategory.dairy);
    expect(r.days, 2.5);
  });
}
