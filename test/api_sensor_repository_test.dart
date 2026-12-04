import 'package:flutter_test/flutter_test.dart';
import 'package:food_box/data/api_sensor_repository.dart';
void main() {
  test('resetToken and dispose reset client cleanly', () {
    final repo = ApiSensorRepository();
    repo.resetToken();
    repo.dispose();
    expect(() => repo.resetToken(), returnsNormally);
  });
}
