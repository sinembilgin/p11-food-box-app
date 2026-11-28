import 'dart:async';
import 'package:flutter/material.dart';
import '../data/sensor_repository.dart';
import '../logic/app_state.dart';
import '../logic/freshness_service.dart';
import '../models/measurement.dart';
import '../services/notification_service.dart';
import 'category_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Measurement? _measurement;
  String? _error;
  Timer? _timer;
  FreshnessStatus? _lastStatus;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final m = await sensorRepository.getLatest();
      if (!mounted) return;
      final status = FreshnessService.evaluate(m, selectedCategory.value).status;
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
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Could not load data: $e');
    }
  }

  Color _color(FreshnessStatus s) => switch (s) {
        FreshnessStatus.fresh => Colors.green,
        FreshnessStatus.risk => Colors.orange,
        FreshnessStatus.spoiled => Colors.red,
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
      appBar: AppBar(
        title: const Text('Food Storage'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined),
            tooltip: 'Test notification',
            onPressed: () =>
                NotificationService.show('Test', 'Notifications are working'),
          ),
          IconButton(
            icon: const Icon(Icons.category_outlined),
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
                  ? const CircularProgressIndicator()
                  : Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(_error!),
                    ),
            )
          : ValueListenableBuilder<FoodCategory>(
              valueListenable: selectedCategory,
              builder: (context, category, _) {
                final r = FreshnessService.evaluate(m, category);
                final color = _color(r.status);
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: color.withAlpha(30),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: color, width: 2),
                      ),
                      child: Column(
                        children: [
                          Icon(_icon(r.status), size: 64, color: color),
                          const SizedBox(height: 8),
                          Text(
                            _label(r.status),
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Estimated freshness: ${r.days.toStringAsFixed(0)} days',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.thermostat,
                            label: 'Temperature',
                            value: '${m.temperature.toStringAsFixed(1)} °C',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.water_drop_outlined,
                            label: 'Humidity',
                            value: '${m.humidity.toStringAsFixed(0)} %',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Category: ${category.label}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Last update: ${TimeOfDay.fromDateTime(m.timestamp).format(context)}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32),
            const SizedBox(height: 8),
            Text(label),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
