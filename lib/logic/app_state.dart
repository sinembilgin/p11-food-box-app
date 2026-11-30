import 'package:flutter/foundation.dart';
import 'freshness_service.dart';

/// The food category selected by the user.
final ValueNotifier<FoodCategory> selectedCategory =
    ValueNotifier(FoodCategory.fruitVeg);

/// Whether local spoilage notifications are enabled.
final ValueNotifier<bool> notificationsEnabled = ValueNotifier(true);
