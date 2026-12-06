import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../data/sensor_repository.dart';
import '../models/measurement.dart';
import '../theme/app_design.dart';

class HistoryScreen extends StatefulWidget {
  final List<Measurement>? initialMeasurements;

  const HistoryScreen({super.key, this.initialMeasurements});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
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

  Future<void> _loadHistory({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else {
      _errorMessage = null;
    }
    try {
      final data = await sensorRepository.getLast24Hours();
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
              (m) =>
                  !m.timestamp.isBefore(startTime) && !m.timestamp.isAfter(now),
            )
            .toList()
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    final effectiveMeasurements = filteredMeasurements.isNotEmpty
        ? filteredMeasurements
        : _measurements;

    return Scaffold(
      backgroundColor: AppColors.mainBackground,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryBlue,
          onRefresh: () => _loadHistory(showLoading: false),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppLayout.horizontalMargin),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppLayout.cardWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'History',
                      style: TextStyle(
                        fontSize: AppFontSizes.screenTitle,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Temperature and humidity history',
                      style: TextStyle(
                        fontSize: AppFontSizes.description,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Last 24 Hours',
                        style: TextStyle(
                          fontSize: AppFontSizes.cardLabel,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildChartCard(
                      title: 'Temperature History',
                      unit: '°C',
                      color: AppColors.temperatureChart,
                      data: effectiveMeasurements,
                      startTime: startTime,
                      isTemperature: true,
                    ),
                    const SizedBox(height: AppLayout.cardSpacing),
                    _buildChartCard(
                      title: 'Humidity History',
                      unit: '%',
                      color: AppColors.humidityChart,
                      data: effectiveMeasurements,
                      startTime: startTime,
                      isTemperature: false,
                    ),
                    if (_isLoading && effectiveMeasurements.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ),
                    if (_errorMessage != null && effectiveMeasurements.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(
                                  fontSize: AppFontSizes.description,
                                  color: AppColors.spoiledText,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => _loadHistory(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: AppLayout.cardSpacing),
                  ],
                ),
              ),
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
    final spots = data
        .map(
          (m) => FlSpot(
            m.timestamp.difference(startTime).inMilliseconds / 3600000.0,
            isTemperature ? m.temperature : m.humidity,
          ),
        )
        .toList();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppLayout.cardCornerRadius),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isTemperature ? Icons.thermostat : Icons.water_drop_outlined,
                color: color,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: AppFontSizes.sectionTitle,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Last 24 hours ($unit)',
            style: const TextStyle(
              fontSize: AppFontSizes.description,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 190,
            child: spots.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.show_chart_rounded,
                          size: 36,
                          color: AppColors.inactiveNavigation,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No measurement data available.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: AppFontSizes.description,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                : LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: 24,
                      minY: isTemperature ? null : 0,
                      maxY: isTemperature ? null : 100,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (v) => const FlLine(
                          color: AppColors.divider,
                          strokeWidth: 1,
                          dashArray: [4, 4],
                        ),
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
                            reservedSize: 52,
                            interval: isTemperature ? 1.0 : 20.0,
                            getTitlesWidget: (v, m) {
                              if ((v - v.roundToDouble()).abs() > 0.01) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: Text(
                                  '${v.toStringAsFixed(1)}$unit',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: const TextStyle(
                                    fontSize: AppFontSizes.timestamp,
                                    color: AppColors.secondaryText,
                                  ),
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
                            getTitlesWidget: (v, m) {
                              final time = startTime.add(
                                Duration(minutes: (v * 60).round()),
                              );
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                                  style: const TextStyle(
                                    fontSize: AppFontSizes.timestamp,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      lineTouchData: LineTouchData(
                        enabled: true,
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipColor: (_) => AppColors.primaryText,
                          fitInsideHorizontally: true,
                          fitInsideVertically: true,
                          getTooltipItems: (touchedSpots) {
                            return touchedSpots.map((spot) {
                              return LineTooltipItem(
                                '${spot.y.toStringAsFixed(1)} $unit',
                                const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              );
                            }).toList();
                          },
                        ),
                      ),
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
