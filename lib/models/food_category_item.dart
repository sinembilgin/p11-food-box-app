class FoodCategoryItem {
  final String id;
  final String name;
  final String? description;
  final int defaultShelfLifeDays;
  final double? minSafeTemp;
  final double? maxSafeTemp;
  final double? minSafeRh;
  final double? maxSafeRh;

  const FoodCategoryItem({
    required this.id,
    required this.name,
    this.description,
    required this.defaultShelfLifeDays,
    this.minSafeTemp,
    this.maxSafeTemp,
    this.minSafeRh,
    this.maxSafeRh,
  });

  factory FoodCategoryItem.fromJson(Map<String, dynamic> json) {
    double? numOrNull(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v);
      return null;
    }

    int intOrVal(dynamic v, int fallback) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? fallback;
      return fallback;
    }

    return FoodCategoryItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      description: json['description']?.toString(),
      defaultShelfLifeDays: intOrVal(json['defaultShelfLifeDays'], 7),
      minSafeTemp: numOrNull(json['minSafeTemp']),
      maxSafeTemp: numOrNull(json['maxSafeTemp']),
      minSafeRh: numOrNull(json['minSafeRh']),
      maxSafeRh: numOrNull(json['maxSafeRh']),
    );
  }
}
