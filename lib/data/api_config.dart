import 'api_secrets.dart';

class ApiConfig {
  static const String baseUrl = 'http://192.168.1.117:5020';
  static const String deviceCode = 'box-01';
  static const bool useFakeData = false;

  static String get loginEmailOrUserName => ApiSecrets.username;
  static String get loginPassword => ApiSecrets.password;
}
