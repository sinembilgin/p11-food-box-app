import 'package:shared_preferences/shared_preferences.dart';

import 'api_secrets.dart';

class ApiConfig {
static const bool useFakeData = false;

static const String defaultBaseUrl = 'https://smart-food-box-api.onrender.com';
static String baseUrl = defaultBaseUrl;

static const String deviceCode = 'box-01';
static const String loginEmailOrUserName = ApiSecrets.username;
static const String loginPassword = ApiSecrets.password;

static Future<void> load() async {
final prefs = await SharedPreferences.getInstance();
baseUrl = prefs.getString('base_url') ?? defaultBaseUrl;
}

static Future<void> setBaseUrl(String url) async {
var v = url.trim();
while (v.endsWith('/')) {
  v = v.substring(0, v.length - 1);
}
if (v.isEmpty) return;
baseUrl = v;
final prefs = await SharedPreferences.getInstance();
await prefs.setString('base_url', v);
}
}
