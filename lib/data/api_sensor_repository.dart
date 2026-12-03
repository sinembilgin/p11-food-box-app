import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../models/alert_item.dart';
import '../models/measurement.dart';
import 'api_config.dart';
import 'api_secrets.dart';
import 'sensor_repository.dart';

class _Reading {
  final String type;
  final double value;
  final String? status;
  final DateTime at;

  _Reading(this.type, this.value, this.status, this.at);
}

class ApiSensorRepository implements SensorRepository {
  final _client = http.Client();
  String? _token;

  Future<String> _ensureToken({bool forceRefresh = false}) async {
    if (!forceRefresh && _token != null && _token!.isNotEmpty) {
      return _token!;
    }
    final loginUri = Uri.parse('${ApiConfig.baseUrl}/api/auth/login');
    final response = await _client
        .post(
          loginUri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'emailOrUserName': ApiSecrets.username,
            'password': ApiSecrets.password,
          }),
        )
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw Exception('Login failed with status ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final token = decoded['token'] as String?;
    if (token == null || token.isEmpty) {
      throw Exception('Login response did not contain a token');
    }
    _token = token;
    return token;
  }

  Future<dynamic> _get(String path, [Map<String, String>? query]) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path')
        .replace(queryParameters: query);

    var token = await _ensureToken();
    var response = await _client
        .get(uri, headers: {'Authorization': 'Bearer $token'})
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 401) {
      token = await _ensureToken(forceRefresh: true);
      response = await _client
          .get(uri, headers: {'Authorization': 'Bearer $token'})
          .timeout(const Duration(seconds: 8));
    }

    if (response.statusCode != 200) {
      throw Exception('Server returned ${response.statusCode} for $path');
    }
    return jsonDecode(response.body);
  }

  static int _rank(String? s) {
    if (s == 'Critical') return 2;
    if (s == 'Warning') return 1;
    return 0;
  }

  static String _status(int rank) {
    if (rank == 2) return 'spoiled';
    if (rank == 1) return 'risk';
    return 'fresh';
  }

  @override
  Future<Measurement> getLatest() async {
    final data = await _get('/api/boxes') as List<dynamic>;
    final boxes = List.from(data);
    if (boxes.isEmpty) throw Exception('No boxes found');
    final box = boxes.firstWhere(
      (b) => b['deviceCode'] == ApiConfig.deviceCode,
      orElse: () => boxes.first,
    );
    double? temp;
    double? hum;
    DateTime? time;
    int worst = 0;
    final sensors = box['sensors'] as List<dynamic>;
    for (final item in sensors) {
      final s = item as Map<String, dynamic>;
      final reading = s['latestReading'] as Map<String, dynamic>?;
      if (reading == null) continue;
      final value = (reading['value'] as num).toDouble();
      final at = DateTime.parse(reading['recordedAt'] as String).toLocal();
      if (time == null || at.isAfter(time)) time = at;
      worst = max(worst, _rank(reading['status'] as String?));
      if (s['sensorType'] == 'Temperature') temp = value;
      if (s['sensorType'] == 'Humidity') hum = value;
    }
    if (temp == null || hum == null) {
      throw Exception('Temperature or humidity reading is missing');
    }
    return Measurement(
      temperature: temp,
      humidity: hum,
      timestamp: time ?? DateTime.now(),
      status: _status(worst),
    );
  }

  @override
  Future<List<Measurement>> getLast24Hours() async {
    final data = await _get('/api/boxes/${ApiConfig.deviceCode}/readings', {
      'limit': '500',
    }) as List<dynamic>;
    final readings = <_Reading>[];
    for (final item in data) {
      final r = item as Map<String, dynamic>;
      readings.add(
        _Reading(
          r['sensorType'] as String,
          (r['value'] as num).toDouble(),
          r['status'] as String?,
          DateTime.parse(r['recordedAt'] as String).toLocal(),
        ),
      );
    }
    readings.sort((a, b) => a.at.compareTo(b.at));

    double? temp;
    double? hum;
    int tRank = 0;
    int hRank = 0;
    final result = <Measurement>[];
    for (final r in readings) {
      if (r.type == 'Temperature') {
        temp = r.value;
        tRank = _rank(r.status);
      } else if (r.type == 'Humidity') {
        hum = r.value;
        hRank = _rank(r.status);
      } else {
        continue;
      }
      if (temp != null && hum != null) {
        result.add(
          Measurement(
            temperature: temp,
            humidity: hum,
            timestamp: r.at,
            status: _status(max(tRank, hRank)),
          ),
        );
      }
    }

    final cutoff = DateTime.now().subtract(const Duration(hours: 24));
    final recent = result.where((m) => m.timestamp.isAfter(cutoff)).toList();
    return recent.isNotEmpty ? recent : result;
  }

  @override
  Future<List<AlertItem>> getAlerts() async {
    final data = await _get(
      '/api/boxes/${ApiConfig.deviceCode}/alerts',
    ) as List<dynamic>;
    final alerts = <AlertItem>[];
    for (final item in data) {
      final a = item as Map<String, dynamic>;
      alerts.add(
        AlertItem(
          id: a['id'] as int,
          message: a['message'] as String,
          severity: a['severity'] as String,
          isRead: a['isRead'] as bool,
          createdAt: DateTime.parse(a['createdAt'] as String).toLocal(),
        ),
      );
    }
    return alerts;
  }
}