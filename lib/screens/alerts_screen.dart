import 'package:flutter/material.dart';
import '../data/sensor_repository.dart';
import '../models/alert_item.dart';
import '../services/notification_service.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  late Future<List<AlertItem>> _alertsFuture;
  final Set<int> _notifiedIds = <int>{};

  @override
  void initState() {
    super.initState();
    _alertsFuture = _loadAndNotify();
  }

  Future<List<AlertItem>> _loadAndNotify() async {
    final alerts = await sensorRepository.getAlerts();
    for (final a in alerts) {
      if (!a.isRead && _notifiedIds.add(a.id)) {
        final title = a.severity == 'High'
            ? 'Critical Food Box Alert'
            : 'Food Box Warning';
        await NotificationService.show(title, a.message, id: a.id);
      }
    }
    return alerts;
  }

  Future<void> _refresh() async {
    final next = _loadAndNotify();
    setState(() {
      _alertsFuture = next;
    });
    await next;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: FutureBuilder<List<AlertItem>>(
        future: _alertsFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final alerts = snapshot.data!;
          if (alerts.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 240),
                  Center(child: Text('No alerts')),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: alerts.length,
              itemBuilder: (context, i) {
                final a = alerts[i];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListTile(
                    leading: Icon(
                      Icons.warning_amber_rounded,
                      color: a.severity == 'High' ? Colors.red : Colors.orange,
                    ),
                    title: Text(a.message),
                    subtitle: Text(
                        TimeOfDay.fromDateTime(a.createdAt).format(context)),
                    trailing: a.isRead
                        ? null
                        : const Icon(Icons.circle,
                            size: 10, color: Colors.blue),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
