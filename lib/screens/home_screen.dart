import 'dart:async';

import 'package:flutter/material.dart';

import '../data/sensor_repository.dart';
import '../logic/app_state.dart';
import '../logic/freshness_service.dart';
import '../models/device_status.dart';
import '../models/measurement.dart';
import '../services/notification_service.dart';
import '../theme/app_design.dart';
import 'category_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.isActive = true});

  final bool isActive;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  Measurement? _measurement;
  DeviceStatus? _device;
  String? _error;
  Timer? _timer;

  void _startPolling() {
    _timer?.cancel();
    if (!widget.isActive) return;
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _load());
  }

  void _stopPolling() {
    _timer?.cancel();
    _timer = null;
  }
  FreshnessStatus? _lastStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.isActive) {
      _load();
      _startPolling();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.isActive) {
      _load();
      _startPolling();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _stopPolling();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopPolling();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final m = await sensorRepository.getLatest();
      DeviceStatus? device;
      try {
        device = await sensorRepository.getDeviceStatus();
      } catch (_) {}
      if (!mounted) return;
      final status = FreshnessService.evaluate(
        m,
        selectedCategory.value,
      ).status;
      if (_lastStatus != null &&
          _lastStatus != status &&
          status != FreshnessStatus.fresh) {
        NotificationService.show(
          status == FreshnessStatus.spoiled ? 'Food spoiled' : 'Food at risk',
          'Check your food box.',
        );
      }
      _lastStatus = status;
      setState(() {
        _measurement = m;
        _device = device;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Could not load data: $e');
    }
  }

  (Color bg, Color fg) _badgeColors(FreshnessStatus s) => switch (s) {
    FreshnessStatus.fresh => (AppColors.freshBg, AppColors.freshText),
    FreshnessStatus.risk => (AppColors.riskBg, AppColors.riskText),
    FreshnessStatus.spoiled => (AppColors.spoiledBg, AppColors.spoiledText),
  };

  String _label(FreshnessStatus s) => switch (s) {
    FreshnessStatus.fresh => 'Fresh',
    FreshnessStatus.risk => 'Risk',
    FreshnessStatus.spoiled => 'Spoiled',
  };

  IconData _icon(FreshnessStatus s) => switch (s) {
    FreshnessStatus.fresh => Icons.check_circle_outline,
    FreshnessStatus.risk => Icons.warning_amber_rounded,
    FreshnessStatus.spoiled => Icons.cancel_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final m = _measurement;
    return Scaffold(
      backgroundColor: AppColors.mainBackground,
      appBar: AppBar(
        backgroundColor: AppColors.mainBackground,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Food Storage',
          style: TextStyle(
            fontSize: AppFontSizes.screenTitle,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryText,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.category_outlined,
              color: AppColors.primaryBlue,
            ),
            tooltip: 'Food category',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CategoryScreen()),
            ),
          ),
        ],
      ),
      body: m == null
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator(
                      color: AppColors.primaryBlue,
                    )
                  : Padding(
                      padding: const EdgeInsets.all(AppLayout.horizontalMargin),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: AppFontSizes.description,
                              color: AppColors.secondaryText,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: _load,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
            )
          : RefreshIndicator(
              color: AppColors.primaryBlue,
              onRefresh: _load,
              child: ValueListenableBuilder<FoodCategory>(
                valueListenable: selectedCategory,
                builder: (context, category, _) {
                  final r = FreshnessService.evaluate(m, category);
                  final (badgeBg, badgeFg) = _badgeColors(r.status);
                  return ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppLayout.horizontalMargin,
                      vertical: 16,
                    ),
                    children: [
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppLayout.cardWidth,
                            minHeight: AppLayout.freshnessCardHeight,
                          ),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(
                                AppLayout.cardCornerRadius,
                              ),
                              border: Border.all(color: AppColors.divider),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Food Freshness Status',
                                  style: TextStyle(
                                    fontSize: AppFontSizes.sectionTitle,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: badgeBg,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _icon(r.status),
                                        size: 20,
                                        color: badgeFg,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _label(r.status),
                                        style: TextStyle(
                                          fontSize: AppFontSizes.sectionTitle,
                                          fontWeight: FontWeight.w700,
                                          color: badgeFg,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'Estimated remaining freshness',
                                  style: TextStyle(
                                    fontSize: AppFontSizes.cardLabel,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${r.days.toStringAsFixed(0)} days',
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _DeviceStrip(
                        device: _device,
                        lastMeasurement: m.timestamp,
                      ),
                      const SizedBox(height: AppLayout.cardSpacing),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppLayout.cardWidth,
                            minHeight: AppLayout.temperatureCardHeight,
                          ),
                          child: _MetricCard(
                            icon: Icons.thermostat,
                            accentColor: AppColors.temperatureChart,
                            label: 'Temperature',
                            value: '${m.temperature.toStringAsFixed(1)} °C',
                          ),
                        ),
                      ),
                      const SizedBox(height: AppLayout.cardSpacing),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppLayout.cardWidth,
                            minHeight: AppLayout.humidityCardHeight,
                          ),
                          child: _MetricCard(
                            icon: Icons.water_drop_outlined,
                            accentColor: AppColors.humidityChart,
                            label: 'Humidity',
                            value: '${m.humidity.toStringAsFixed(0)} %',
                          ),
                        ),
                      ),
                      const SizedBox(height: AppLayout.cardSpacing),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppLayout.cardWidth,
                          ),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(
                                AppLayout.cardCornerRadius,
                              ),
                              border: Border.all(color: AppColors.divider),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.category_outlined,
                                  color: AppColors.primaryBlue,
                                  size: 26,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Food Category',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColors.secondaryText,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        category.label,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Last update: ${TimeOfDay.fromDateTime(m.timestamp.toLocal()).format(context)}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
    );
  }
}

class _DeviceStrip extends StatelessWidget {
  final DeviceStatus? device;
  final DateTime lastMeasurement;

  const _DeviceStrip({required this.device, required this.lastMeasurement});

  @override
  Widget build(BuildContext context) {
    final stale =
        DateTime.now().difference(lastMeasurement) > const Duration(minutes: 3);
    final online = device?.online ?? false;
    final battery = device?.batteryLevel;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        Chip(
          avatar: Icon(
            online ? Icons.wifi : Icons.wifi_off,
            size: 18,
            color: online ? Colors.green : Colors.red,
          ),
          label: Text(online ? 'Online' : 'Offline'),
        ),
        if (battery != null)
          Chip(
            avatar: const Icon(Icons.battery_std, size: 18),
            label: Text('$battery %'),
          ),
        if (device?.isLidOpen != null)
          Chip(
            avatar: Icon(
              device!.isLidOpen! ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
              size: 18,
              color: device!.isLidOpen! ? Colors.orange : Colors.green,
            ),
            label: Text(device!.isLidOpen! ? 'Lid: Open' : 'Lid: Closed'),
          ),
        if (stale)
          const Chip(
            avatar: Icon(Icons.schedule, size: 18, color: Colors.orange),
            label: Text('No recent data'),
          ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String label;
  final String value;

  const _MetricCard({
    required this.icon,
    required this.accentColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppLayout.cardCornerRadius),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 28, color: accentColor),
              const SizedBox(width: 12),
              Text(
                label,
                style: const TextStyle(
                  fontSize: AppFontSizes.cardLabel,
                  fontWeight: FontWeight.w500,
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: AppFontSizes.sensorValue,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}
