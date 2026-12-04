import '../models/measurement.dart';

enum FoodCategory { meat, dairy, fruitVeg, grains, leftovers }

enum FreshnessStatus { fresh, risk, spoiled }

extension FoodCategoryLabel on FoodCategory {
  String get label => switch (this) {
        FoodCategory.meat => 'Meat, Poultry & Fish',
        FoodCategory.dairy => 'Dairy Products',
        FoodCategory.fruitVeg => 'Fresh Fruits & Vegetables',
        FoodCategory.grains => 'Grains, Rice & Seeds (Dry)',
        FoodCategory.leftovers => 'Cooked Leftovers',
      };
}

class FreshnessResult {
  final FreshnessStatus status;
  final double days;
  const FreshnessResult(this.status, this.days);
}

class _Limits {
  final double alarmTemp; // temperature alarm trigger (°C)
  final double rhHigh; // humidity alarm above this (%)
  final double? rhLow; // humidity alarm below this (%), if any
  final double baseDays; // default shelf life
  const _Limits(this.alarmTemp, this.rhHigh, this.rhLow, this.baseDays);
}

class FreshnessService {
  // Source: Master Biological Input Table (Ahmad) and backend seed data.
  static const _limits = {
    FoodCategory.meat: _Limits(4.0, 92, null, 4),
    FoodCategory.dairy: _Limits(4.5, 88, null, 7),
    FoodCategory.fruitVeg: _Limits(7.0, 95, 83, 7),
    FoodCategory.grains: _Limits(20.0, 65, null, 180),
    FoodCategory.leftovers: _Limits(5.0, 92, null, 3),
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

  // A single reading can only show Fresh or Risk. "Spoiled" depends on how
  // many hours the food stayed above the alarm level, which the backend
  // tracks (shelf-life loss, lid-open debounce).
  static FreshnessStatus _byRules(Measurement m, _Limits l) {
    final low = l.rhLow;
    if (m.temperature > l.alarmTemp ||
        m.humidity > l.rhHigh ||
        (low != null && m.humidity < low)) {
      return FreshnessStatus.risk;
    }
    return FreshnessStatus.fresh;
  }

  static FreshnessResult evaluate(Measurement m, FoodCategory c) {
    final l = _limits[c]!;
    final byRules = _byRules(m, l);
    final fromBackend = _parse(m.status);
    // enum order is fresh < risk < spoiled: take the worse of the two
    final status = (fromBackend != null && fromBackend.index > byRules.index)
        ? fromBackend
        : byRules;
    final days = m.estimatedDays ??
        switch (status) {
          FreshnessStatus.fresh => l.baseDays,
          FreshnessStatus.risk => l.baseDays / 2,
          FreshnessStatus.spoiled => 0.0,
        };
    return FreshnessResult(status, days);
  }
}
