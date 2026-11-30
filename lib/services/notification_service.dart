import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../logic/app_state.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: false,
      requestSoundPermission: true,
    );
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
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }
}
