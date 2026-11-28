import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';

import '../models/measurement.dart';

class HistoryScreen extends StatelessWidget {
  final List<Measurement> measurements;

  const HistoryScreen({super.key, required this.measurements});

  static const Color backgroundColor = Color(0xFFF4F7FB);
  static const Color primaryText = Color(0xFF1F2937);
  static const Color secondaryText = Color(0xFF64748B);
  static const Color temperatureColor = Color(0xFF3B82F6);
  static const Color humidityColor = Color(0xFF06B6D4);

  // Mock measurements for testing.
  static List<Measurement> generateMockData() {
    final now = DateTime.now();

    final temperatures = [
      4.2,
      4.5,
      4.8,
      4.6,
      5.2,
      4.9,
      4.7,
      4.4,
      4.8,
      4.5,
      4.3,
      4.2,
      4.4,
    ];

    final humidities = [
      65.0,
      67.0,
      66.0,
      70.0,
      68.0,
      72.0,
      69.0,
      67.0,
      65.0,
      68.0,
      66.0,
      64.0,
      65.0,
    ];

    return List.generate(
      temperatures.length,
      (index) => Measurement(
        temperature: temperatures[index],
        humidity: humidities[index],
        timestamp: now.subtract(Duration(hours: 24 - index * 2)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final startTime = now.subtract(const Duration(hours: 24));

    // Filter and sort measurements from the last 24 hours.
    final filteredMeasurements =
        measurements
            .where(
              (measurement) =>
                  !measurement.timestamp.isBefore(startTime) &&
                  !measurement.timestamp.isAfter(now),
            )
            .toList()
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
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
                data: filteredMeasurements,
                startTime: startTime,
                isTemperature: true,
              ),

              const SizedBox(height: 16),

              _buildChartCard(
                title: 'Humidity History',
                unit: '%',
                color: humidityColor,
                data: filteredMeasurements,
                startTime: startTime,
                isTemperature: false,
              ),

              const SizedBox(height: 16),
            ],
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
