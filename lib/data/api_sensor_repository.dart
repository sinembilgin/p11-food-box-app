import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/alert_item.dart';
import '../models/device_status.dart';
import '../models/food_item.dart';
import '../models/measurement.dart';
import 'api_config.dart';
import 'sensor_repository.dart';

class ApiSensorRepository implements SensorRepository {
String? _token;
String? _tokenBaseUrl;

void resetToken() {
_token = null;
_tokenBaseUrl = null;
}

Future<String> _ensureToken() async {
if (_token != null && _tokenBaseUrl == ApiConfig.baseUrl) {
  return _token!;
}
final activeBaseUrl = ApiConfig.baseUrl;
final res = await http.post(
  Uri.parse('$activeBaseUrl/api/auth/login'),
  headers: {'Content-Type': 'application/json'},
  body: jsonEncode({
    'emailOrUserName': ApiConfig.loginEmailOrUserName,
    'password': ApiConfig.loginPassword,
  }),
);
if (res.statusCode < 200 || res.statusCode >= 300) {
  throw Exception('Login failed (${res.statusCode})');
}
final map = jsonDecode(res.body) as Map<String, dynamic>;
final token = (map['token'] ?? map['accessToken']) as String?;
if (token == null || token.isEmpty) {
  throw Exception('Token missing in login response');
}
_token = token;
_tokenBaseUrl = activeBaseUrl;
return token;
}

Future<dynamic> _getAuth(String path) async {
var token = await _ensureToken();
var res = await http.get(
  Uri.parse('${ApiConfig.baseUrl}$path'),
  headers: {
    'Authorization': 'Bearer $token',
    'Accept': 'application/json',
  },
);
if (res.statusCode == 401) {
  resetToken();
  token = await _ensureToken();
  res = await http.get(
    Uri.parse('${ApiConfig.baseUrl}$path'),
    headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    },
  );
}
if (res.statusCode < 200 || res.statusCode >= 300) {
  throw Exception('GET $path failed (${res.statusCode})');
}
return jsonDecode(res.body);
}

Measurement _measurementFromMap(Map<String, dynamic> map) {
final temp = (map['temperature'] ?? map['temp'] ?? 0) as num;
final hum = (map['humidity'] ?? 0) as num;
final rawTime =
    (map['recordedAt'] ?? map['timestamp'] ?? map['lastSeenAt']) as String?;
final ts =
    rawTime == null ? DateTime.now() : DateTime.parse(rawTime).toLocal();
final days = (map['estimatedDays'] ?? map['remainingDays']) as num?;
return Measurement(
  temperature: temp.toDouble(),
  humidity: hum.toDouble(),
  timestamp: ts,
  status: map['status'] as String?,
  estimatedDays: days?.toDouble(),
);
}

List<Map<String, dynamic>> _asMapList(dynamic raw) {
final list = raw is List
    ? raw
    : ((raw as Map<String, dynamic>)['items'] as List<dynamic>);
return list.cast<Map<String, dynamic>>();
}

@override
Future<Measurement> getLatest() async {
final boxes = _asMapList(await _getAuth('/api/boxes'));
final box = boxes.firstWhere(
  (b) => b['deviceCode'] == ApiConfig.deviceCode,
  orElse: () => boxes.first,
);
return _measurementFromMap(box);
}

@override
Future<List<Measurement>> getLast24Hours() async {
final list = _asMapList(
  await _getAuth('/api/boxes/${ApiConfig.deviceCode}/measurements?hours=24'),
);
return list.map(_measurementFromMap).toList();
}

@override
Future<List<AlertItem>> getAlerts() async {
final list = _asMapList(await _getAuth('/api/alerts'));
return list.map((e) {
  final rawCreated = (e['createdAt'] ?? e['timestamp']) as String?;
  return AlertItem(
    id: (e['id'] as num?)?.toInt() ?? 0,
    message: (e['message'] ?? e['title'] ?? '') as String,
    severity: (e['severity'] ?? 'Medium') as String,
    isRead: (e['isRead'] ?? false) as bool,
    createdAt: rawCreated == null
        ? DateTime.now()
        : DateTime.parse(rawCreated).toLocal(),
  );
}).toList();
}

@override
Future<DeviceStatus> getDeviceStatus() async {
final boxes = _asMapList(await _getAuth('/api/boxes'));
final box = boxes.firstWhere(
  (b) => b['deviceCode'] == ApiConfig.deviceCode,
  orElse: () => boxes.first,
);
final seen = box['lastSeenAt'] as String?;
return DeviceStatus(
  name: box['name'] as String,
  deviceCode: box['deviceCode'] as String,
  online: box['connectionStatus'] == 'Online',
  batteryLevel: (box['batteryLevel'] as num?)?.toInt(),
  lastSeenAt: seen == null ? null : DateTime.parse(seen).toLocal(),
);
}

  Future<void> _postAuth(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('\${ApiConfig.baseUrl}\$path');
    final res = await http.post(
      uri,
      headers: {
        'Authorization': 'Bearer \$token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('POST \$path failed (\${res.statusCode}): \${res.body}');
    }
  }

  @override
  Future<List<FoodItem>> getItems() async {
    final list = _asMapList(
      await _getAuth('/api/boxes/\${ApiConfig.deviceCode}/items'),
    );
    return list.map(FoodItem.fromJson).toList();
  }

  @override
  Future<void> consumeItem(String itemId, double quantity) async {
    await _postAuth(
      '/api/items/\$itemId/consume',
      {'consumedQuantity': quantity},
    );
  }

  @override
  Future<void> wasteItem(String itemId, double quantity, String reason) async {
    await _postAuth(
      '/api/items/\$itemId/waste',
      {
        'wastedQuantity': quantity,
        'reason': reason,
      },
    );
  }
}
