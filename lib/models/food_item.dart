class FoodItem {
  final String id;
  final String name;
  final String category;
  final double quantity;
  final String quantityUnit;
  final String status; // "Fresh", "Consumed", "Spoiled"
  final String freshnessStatus; // "Fresh", "Risk", "Spoiled"
  final int estimatedRemainingDays;
  final DateTime? expectedExpirationAt;
  final String? notes;

  const FoodItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.quantityUnit,
    required this.status,
    required this.freshnessStatus,
    required this.estimatedRemainingDays,
    this.expectedExpirationAt,
    this.notes,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    final rawDays = json['estimatedRemainingDays'];
    final days = rawDays is num
        ? rawDays.round()
        : int.tryParse(rawDays?.toString() ?? '') ?? 0;
    final expRaw = json['expectedExpirationAt']?.toString();
    return FoodItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Item',
      category: json['category']?.toString() ?? 'General',
      quantity: json['quantity'] is num ? (json['quantity'] as num).toDouble() : double.tryParse(json['quantity']?.toString() ?? '') ?? 0.0,
      quantityUnit: json['quantityUnit']?.toString() ?? 'g',
      status: json['status']?.toString() ?? 'Fresh',
      freshnessStatus: json['freshnessStatus']?.toString() ?? 'Fresh',
      estimatedRemainingDays: days,
      expectedExpirationAt:
          expRaw == null || expRaw.isEmpty ? null : DateTime.tryParse(expRaw)?.toLocal(),
      notes: json['notes']?.toString(),
    );
  }

  bool get isClosed =>
      status.toLowerCase() == 'consumed' || quantity <= 0;
}
