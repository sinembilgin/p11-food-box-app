import 'package:flutter_test/flutter_test.dart';
import 'package:food_box/logic/app_state.dart';
import 'package:food_box/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('show and showAlertOnce return early when notifications disabled', () async {
    SharedPreferences.setMockInitialValues({});
    notificationsEnabled.value = false;
    await NotificationService.show('Alert', 'Body');
    await NotificationService.showAlertOnce(42, 'Alert', 'Body');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('shown_alert_ids'), isNull);
  });
  test('showAlertOnce records alert id and skips duplicate calls', () async {
    SharedPreferences.setMockInitialValues({});
    notificationsEnabled.value = true;
    await NotificationService.showAlertOnce(101, 'Risk', 'Check box');
    await NotificationService.showAlertOnce(101, 'Risk', 'Check box');
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList('shown_alert_ids');
    expect(ids, ['101']);
  });
}
