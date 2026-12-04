import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/app_state.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static const _shownKey = 'shown_alert_ids';

  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: false,
      requestSoundPermission: true,
    );
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: android,
          iOS: darwin,
          macOS: darwin,
        ),
      );
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _ready = true;
    } catch (_) {}
  }

  static Future<void> show(String title, String body, {int id = 0}) async {
    if (!notificationsEnabled.value) {
      return;
    }
    if (!_ready) {
      await init();
    }
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      presentBanner: true,
      presentList: true,
    );
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'food_box_alerts',
        'Food box alerts',
        channelDescription: 'Spoilage risk alerts',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: darwinDetails,
      macOS: darwinDetails,
    );
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (_) {}
  }

  /// Shows the notification only the first time this alert id is seen.
  static Future<void> showAlertOnce(int id, String title, String body) async {
    if (!notificationsEnabled.value) {
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final shown = prefs.getStringList(_shownKey) ?? <String>[];
    if (shown.contains('$id')) return;
    shown.add('$id');
    await prefs.setStringList(
      _shownKey,
      shown.length > 200 ? shown.sublist(shown.length - 200) : shown,
    );
    await show(title, body, id: id);
  }
}