import '../models/measurement.dart';

enum FoodCategory { fruitVeg, dairy, meat }

enum FreshnessStatus { fresh, risk, spoiled }

extension FoodCategoryLabel on FoodCategory {
  String get label => switch (this) {
        FoodCategory.fruitVeg => 'Fruit & Vegetables',
        FoodCategory.dairy => 'Dairy',
        FoodCategory.meat => 'Meat',
      };
}

class FreshnessResult {
  final FreshnessStatus status;
  final double days;
  const FreshnessResult(this.status, this.days);
}

class _Limits {
  final double minTemp, maxTemp, minHum, maxHum, baseDays;
  const _Limits(
      this.minTemp, this.maxTemp, this.minHum, this.maxHum, this.baseDays);
}

class FreshnessService {
  // TEMPORARY values. Replace with the genetic engineer's table.
  static const _limits = {
    FoodCategory.fruitVeg: _Limits(0, 8, 50, 90, 7),
    FoodCategory.dairy: _Limits(0, 5, 50, 90, 5),
    FoodCategory.meat: _Limits(-2, 4, 50, 90, 3),
  };

  static FreshnessStatus? _parse(String? s) {
    switch (s?.toLowerCase()) {
      case 'fresh':
        return FreshnessStatus.fresh;
      case 'risk':
        return FreshnessStatus.risk;
      case 'spoiled':
        return FreshnessStatus.spoiled;
      default:
        return null;
    }
  }

  static FreshnessStatus _byRules(Measurement m, _Limits l) {
    if (m.temperature > l.maxTemp + 3) return FreshnessStatus.spoiled;
    if (m.temperature > l.maxTemp ||
        m.temperature < l.minTemp ||
        m.humidity < l.minHum ||
        m.humidity > l.maxHum) {
      return FreshnessStatus.risk;
    }
    return FreshnessStatus.fresh;
  }

  /// Uses the backend's status if it exists, otherwise the temporary rules.
  static FreshnessResult evaluate(Measurement m, FoodCategory c) {
    final l = _limits[c]!;
    final status = _parse(m.status) ?? _byRules(m, l);
    final days = m.estimatedDays ??
        switch (status) {
          FreshnessStatus.fresh => l.baseDays,
          FreshnessStatus.risk => l.baseDays / 2,
          FreshnessStatus.spoiled => 0.0,
        };
    return FreshnessResult(status, days);
  }
}
