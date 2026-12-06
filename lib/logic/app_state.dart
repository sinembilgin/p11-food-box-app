import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'freshness_service.dart';

/// The food category selected by the user.
final ValueNotifier<FoodCategory> selectedCategory = ValueNotifier(
  FoodCategory.fruitVeg,
);

/// Whether local spoilage notifications are enabled.
final ValueNotifier<bool> notificationsEnabled = ValueNotifier(true);

const String _notificationsKey = 'notifications_enabled';

/// Loads the saved notification preference.
Future<void> loadNotificationPreference() async {
  final prefs = await SharedPreferences.getInstance();

  notificationsEnabled.value = prefs.getBool(_notificationsKey) ?? true;
}

/// Updates and saves the notification preference.
Future<void> setNotificationPreference(bool enabled) async {
  final prefs = await SharedPreferences.getInstance();

  final saved = await prefs.setBool(_notificationsKey, enabled);

  if (!saved) {
    throw StateError('Could not save notification preference');
  }

  notificationsEnabled.value = enabled;
}
