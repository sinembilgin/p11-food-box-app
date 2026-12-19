import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/alert_item.dart';
import '../models/device_status.dart';
import '../models/food_category_item.dart';
import '../models/food_item.dart';
import '../models/measurement.dart';
import 'api_config.dart';
import 'sensor_repository.dart';

class ApiSensorRepository implements SensorRepository {
  final http.Client _client = http.Client();
  String? _token;

  @override
  void dispose() {
    _client.close();
  }

Future<String> _ensureToken() async {
if (_token != null && _token!.isNotEmpty) return _token!;
final uri = Uri.parse('${ApiConfig.baseUrl}/api/auth/login');
final res = await _client.post(
  uri,
  headers: {'Content-Type': 'application/json'},
  body: jsonEncode({
    'emailOrUserName': ApiConfig.loginEmailOrUserName,
    'password': ApiConfig.loginPassword,
  }),
);
if (res.statusCode < 200 || res.statusCode >= 300) {
  throw Exception('Giris basarisiz (${res.statusCode}): ${res.body}');
}
final body = jsonDecode(res.body);
final token = (body is Map ? (body['token'] ?? body['accessToken'] ?? (body['data'] is Map ? body['data']['token'] : null)) : null)?.toString();
if (token == null || token.isEmpty) {
  throw Exception('Token alinamadi');
}
_token = token;
return token;
}

Future<dynamic> _getAuth(String path) async {
final token = await _ensureToken();
final uri = Uri.parse('${ApiConfig.baseUrl}$path');
var res = await _client.get(uri, headers: {'Authorization': 'Bearer $token'});
if (res.statusCode == 401) {
  _token = null;
  final fresh = await _ensureToken();
  res = await _client.get(uri, headers: {'Authorization': 'Bearer $fresh'});
}
if (res.statusCode < 200 || res.statusCode >= 300) {
  throw Exception('API hatasi ($path - ${res.statusCode}): ${res.body}');
}
if (res.body.trim().isEmpty) return [];
return jsonDecode(res.body);
}

Future<void> _postAuth(String path, Map<String, dynamic> payload) async {
final token = await _ensureToken();
final uri = Uri.parse('${ApiConfig.baseUrl}$path');
var res = await _client.post(
  uri,
  headers: {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
  },
  body: jsonEncode(payload),
);
if (res.statusCode == 401) {
  _token = null;
  final fresh = await _ensureToken();
  res = await _client.post(
    uri,
    headers: {
      'Authorization': 'Bearer $fresh',
      'Content-Type': 'application/json',
    },
    body: jsonEncode(payload),
  );
}
if (res.statusCode < 200 || res.statusCode >= 300) {
  throw Exception('API POST hatasi ($path - ${res.statusCode}): ${res.body}');
}
}

Future<void> _patchAuth(String path, {Map<String, dynamic>? payload}) async {
  final uri = Uri.parse("${ApiConfig.baseUrl}$path");
  Future<http.Response> send(String token) => _client.patch(uri, headers: {"Accept": "application/json", "Authorization": "Bearer $token", if (payload != null) "Content-Type": "application/json"}, body: payload == null ? null : jsonEncode(payload));
  var token = await _ensureToken();
  var res = await send(token);
  if (res.statusCode == 401) { _token = null; token = await _ensureToken(); res = await send(token); }
  if (res.statusCode == 401) throw Exception("Unauthorized (401): please check API token.");
  if (res.statusCode == 404) throw Exception("Not found (404): resource or box does not exist.");
  if (res.statusCode < 200 || res.statusCode >= 300) throw Exception("HTTP ${res.statusCode} on $path: ${res.body}");
}

List<Map<dynamic, dynamic>> _asMapList(dynamic raw) {
final items = raw is List ? raw : (raw is Map && raw['items'] is List ? raw['items'] : const []);
return List<Map<dynamic, dynamic>>.from(items.whereType<Map>());
}

Map<dynamic, dynamic> _selectBox(List<Map<dynamic, dynamic>> boxes) {
if (boxes.isEmpty) throw Exception('Bagli akilli saklama kutusu bulunamadi');
return boxes.firstWhere(
  (b) => _parseString(b['deviceCode']) == ApiConfig.deviceCode,
  orElse: () => boxes.first,
);
}

@override
Future<Measurement> getLatest() async {
final box = _selectBox(_asMapList(await _getAuth('/api/boxes')));
double? temp;
double? hum;
DateTime? latestTs;
String? latestStatus;
if (box['sensors'] is List) {
  for (final s in List.from(box['sensors']).whereType<Map>()) {
    final type = _parseString(s['sensorType']).toLowerCase();
    final r = s['latestReading'];
    if (r is Map) {
      final val = _parseDouble(r['value']);
      final recAt = _parseDateTime(r['recordedAt']);
      if (recAt != null && (latestTs == null || recAt.isAfter(latestTs))) {
        latestTs = recAt;
      }
      if (type == 'temperature') {
        temp = val;
        latestStatus ??= _parseNullableString(r['status']);
      } else if (type == 'humidity') {
        hum = val;
      }
    }
  }
}
return Measurement(
  temperature: temp ?? _parseDouble(box['temperature'] ?? box['temp']),
  humidity: hum ?? _parseDouble(box['humidity']),
  timestamp: latestTs ?? _parseDateTime(box['lastSeenAt']) ?? DateTime.now(),
  status: latestStatus ?? _parseNullableString(box['status']),
);
}

@override
Future<List<Measurement>> getLast24Hours() async {
    final readings = _asMapList(
      await _getAuth(
        '/api/boxes/${ApiConfig.deviceCode}/analytics/readings?hours=24&bucketMinutes=0',
      ),
    );

    final temperatures = <DateTime, double>{};
    final humidities = <DateTime, double>{};
    final statuses = <DateTime, String?>{};
    final timestamps = <DateTime>{};

    for (final r in readings) {
      final ts = _parseDateTime(r['recordedAt'] ?? r['timestamp'] ?? r['createdAt']);
      if (ts == null) continue;
      timestamps.add(ts);

      final type = _parseString(r['sensorType'] ?? r['type']).toLowerCase();
      final val = _parseDouble(r['value']);
      final status = _parseNullableString(r['status']);
      if (status != null) {
        statuses[ts] = status;
      }

      if (type.contains('temp')) {
        temperatures[ts] = val;
      } else if (type.contains('hum')) {
        humidities[ts] = val;
      }
    }

    final sortedTs = timestamps.toList()..sort();
    final measurements = <Measurement>[];
    double? lastTemp;
    double? lastHum;

    for (final ts in sortedTs) {
      if (temperatures.containsKey(ts)) {
        lastTemp = temperatures[ts];
      }
      if (humidities.containsKey(ts)) {
        lastHum = humidities[ts];
      }
      if (lastTemp == null && lastHum == null) continue;

      measurements.add(
        Measurement(
          temperature: lastTemp ?? 0.0,
          humidity: lastHum ?? 0.0,
          timestamp: ts,
          status: statuses[ts],
        ),
      );
    }

    measurements.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    return measurements;
  }
@override
Future<List<AlertItem>> getAlerts() async {
final raw = await _getAuth('/api/boxes/${ApiConfig.deviceCode}/alerts');
return _asMapList(raw)
    .map((e) => AlertItem(
          id: _parseInt(e['id']),
          message: _parseString(e['message'] ?? e['title']),
          severity: _parseString(e['severity'], fallback: 'Medium'),
          isRead: _parseBool(e['isRead']),
          createdAt: _parseDateTime(e['createdAt'] ?? e['timestamp']) ?? DateTime.now(),
        ))
    .toList();
}

@override
Future<void> markAlertAsRead(int id) async {
  await _patchAuth('/api/alerts/$id/read');
}

@override
Future<void> markAllAlertsAsRead() async {
  await _patchAuth('/api/boxes/${ApiConfig.deviceCode}/alerts/read');
}

@override
Future<DeviceStatus> getDeviceStatus() async {
final box = _selectBox(_asMapList(await _getAuth('/api/boxes')));
final rawBattery = box['batteryLevel'];
return DeviceStatus(
  name: _parseString(box['name'], fallback: 'Smart Food Box'),
  deviceCode: _parseString(box['deviceCode'], fallback: ApiConfig.deviceCode),
  online: _parseString(box['connectionStatus']).toLowerCase() == 'online',
  batteryLevel: rawBattery == null ? null : _parseInt(rawBattery),
  lastSeenAt: _parseDateTime(box['lastSeenAt']),
  isLidOpen: box['isLidOpen'] is bool ? box['isLidOpen'] as bool : null,
  weightGrams: box['weight'] == null ? null : _parseDouble(box['weight']),
);
}

@override
Future<List<FoodItem>> getItems() async {
final raw = await _getAuth('/api/boxes/${ApiConfig.deviceCode}/items');
return _asMapList(raw)
    .map((e) => FoodItem.fromJson(Map<String, dynamic>.from(e)))
    .toList();
}

@override
Future<void> consumeItem(String itemId, double quantity) async {
await _postAuth('/api/items/$itemId/consume', {'consumedQuantity': quantity});
}

@override
Future<void> wasteItem(String itemId, double quantity, String reason) async {
await _postAuth('/api/items/$itemId/waste', {'wastedQuantity': quantity, 'reason': reason});
}

double _parseDouble(dynamic v, {double fallback = 0.0}) {
if (v is num) return v.toDouble();
if (v is String) return double.tryParse(v) ?? fallback;
return fallback;
}

int _parseInt(dynamic v, {int fallback = 0}) {
if (v is int) return v;
if (v is num) return v.toInt();
if (v is String) return int.tryParse(v) ?? fallback;
return fallback;
}

bool _parseBool(dynamic v) {
if (v is bool) return v;
if (v is String) return v.toLowerCase() == 'true';
return false;
}

String _parseString(dynamic v, {String fallback = ''}) {
if (v == null) return fallback;
return v.toString();
}

String? _parseNullableString(dynamic v) {
if (v == null) return null;
final s = v.toString().trim();
return s.isEmpty ? null : s;
}

DateTime? _parseDateTime(dynamic v) {
if (v == null) return null;
if (v is DateTime) return v;
if (v is String) return DateTime.tryParse(v);
return null;
}

  
  @override
  Future<List<FoodCategoryItem>> getCategories() async {
    final raw = await _getAuth('/api/categories');
    return _asMapList(raw)
        .map<FoodCategoryItem>(
          (e) => FoodCategoryItem.fromJson(Map<String, dynamic>.from(e)),
        )
        .where((c) => c.id.isNotEmpty && c.name.isNotEmpty)
        .toList();
  }

  @override
  Future<void> addItem({
    required String categoryId,
    required String name,
    required double quantity,
    required String quantityUnit,
    required DateTime expectedExpirationAt,
    String? notes,
  }) async {
    await _postAuth('/api/boxes/${ApiConfig.deviceCode}/items', {
      'categoryId': categoryId,
      'name': name.trim(),
      'quantity': quantity,
      'quantityUnit': quantityUnit,
      'expectedExpirationAt': expectedExpirationAt.toUtc().toIso8601String(),
      'notes': (notes == null || notes.trim().isEmpty) ? null : notes.trim(),
    });
  }

  void resetToken() {
    _token = null;
  }

}
