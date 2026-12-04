import 'package:flutter_test/flutter_test.dart';
import 'package:food_box/logic/freshness_service.dart';
import 'package:food_box/models/measurement.dart';

Measurement m(double t, double h, {String? status}) => Measurement(
      temperature: t,
      humidity: h,
      timestamp: DateTime(2026, 12, 1),
      status: status,
    );

void main() {
  test('dairy at 3 C and 82% is fresh', () {
    final r = FreshnessService.evaluate(m(3, 82), FoodCategory.dairy);
    expect(r.status, FreshnessStatus.fresh);
  });

  test('dairy above 4.5 C is risk', () {
    final r = FreshnessService.evaluate(m(5, 82), FoodCategory.dairy);
    expect(r.status, FreshnessStatus.risk);
  });

  test('meat above 4.0 C is risk', () {
    final r = FreshnessService.evaluate(m(4.5, 88), FoodCategory.meat);
    expect(r.status, FreshnessStatus.risk);
  });

  test('produce above 95% humidity is risk (condensation)', () {
    final r = FreshnessService.evaluate(m(4, 97), FoodCategory.fruitVeg);
    expect(r.status, FreshnessStatus.risk);
  });

  test('produce below 83% humidity is risk (wilting)', () {
    final r = FreshnessService.evaluate(m(4, 80), FoodCategory.fruitVeg);
    expect(r.status, FreshnessStatus.risk);
  });

  test('backend spoiled status overrides the rules', () {
    final r = FreshnessService.evaluate(
        m(3, 82, status: 'spoiled'), FoodCategory.dairy);
    expect(r.status, FreshnessStatus.spoiled);
    expect(r.days, 0);
  });
}
