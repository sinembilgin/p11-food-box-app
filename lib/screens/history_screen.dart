import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../data/api_sensor_repository.dart';
import '../models/measurement.dart';

class HistoryScreen extends StatefulWidget {
  final List<Measurement>? initialMeasurements;

  const HistoryScreen({super.key, this.initialMeasurements});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const Color backgroundColor = Color(0xFFF4F7FB);
  static const Color primaryText = Color(0xFF1F2937);
  static const Color secondaryText = Color(0xFF64748B);
  static const Color temperatureColor = Color(0xFF3B82F6);
  static const Color humidityColor = Color(0xFF06B6D4);

  final ApiSensorRepository _repository = ApiSensorRepository();
  List<Measurement> _measurements = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.initialMeasurements != null) {
      _measurements = List<Measurement>.from(widget.initialMeasurements!);
      _isLoading = false;
    }
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    if (_measurements.isEmpty) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else {
      _errorMessage = null;
    }

    try {
      final data = await _repository.getLast24Hours();
      if (!mounted) return;
      setState(() {
        _measurements = data;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not load 24h sensor history from backend.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final startTime = now.subtract(const Duration(hours: 24));

    final filteredMeasurements =
        _measurements
            .where(
              (measurement) =>
                  !measurement.timestamp.isBefore(startTime) &&
                  !measurement.timestamp.isAfter(now),
            )
            .toList()
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final effectiveMeasurements =
        filteredMeasurements.isNotEmpty ? filteredMeasurements : _measurements;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
        onRefresh: _loadHistory,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'History',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: primaryText,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Temperature and humidity history',
                style: TextStyle(fontSize: 14, color: secondaryText),
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFDBEAFE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Last 24 Hours',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              _buildChartCard(
                title: 'Temperature History',
                unit: '°C',
                color: temperatureColor,
                data: effectiveMeasurements,
                startTime: startTime,
                isTemperature: true,
              ),

              const SizedBox(height: 16),

              _buildChartCard(
                title: 'Humidity History',
                unit: '%',
                color: humidityColor,
                data: effectiveMeasurements,
                startTime: startTime,
                isTemperature: false,
              ),

              if (_isLoading && effectiveMeasurements.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (_errorMessage != null && effectiveMeasurements.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                      TextButton(
                        onPressed: _loadHistory,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildChartCard({
    required String title,
    required String unit,
    required Color color,
    required List<Measurement> data,
    required DateTime startTime,
    required bool isTemperature,
  }) {
    final spots = data.map((measurement) {
      final hours =
          measurement.timestamp.difference(startTime).inMilliseconds /
          3600000.0;

      return FlSpot(
        hours,
        isTemperature ? measurement.temperature : measurement.humidity,
      );
    }).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: primaryText,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Last 24 hours ($unit)',
            style: const TextStyle(fontSize: 12, color: secondaryText),
          ),

          const SizedBox(height: 24),

          SizedBox(
            height: 190,
            child: spots.isEmpty
                ? const Center(
                    child: Text(
                      'No measurement data available.',
                      style: TextStyle(color: secondaryText, fontSize: 14),
                    ),
                  )
                : LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: 24,

                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) {
                          return const FlLine(
                            color: Color(0xFFE2E8F0),
                            strokeWidth: 1,
                            dashArray: [4, 4],
                          );
                        },
                      ),

                      borderData: FlBorderData(show: false),

                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),

                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),

                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 44,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                '${value.toStringAsFixed(1)}$unit',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: secondaryText,
                                ),
                              );
                            },
                          ),
                        ),

                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: 6,
                            getTitlesWidget: (value, meta) {
                              final time = startTime.add(
                                Duration(minutes: (value * 60).round()),
                              );

                              final hour = time.hour.toString().padLeft(2, '0');

                              final minute = time.minute.toString().padLeft(
                                2,
                                '0',
                              );

                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  '$hour:$minute',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: secondaryText,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      lineTouchData: const LineTouchData(enabled: true),

                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: false,
                          color: color,
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dotData: FlDotData(show: spots.length == 1),
                          belowBarData: BarAreaData(
                            show: true,
                            color: color.withAlpha(25),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
