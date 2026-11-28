import 'package:flutter/material.dart';
import '../data/sensor_repository.dart';
import '../models/alert_item.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: FutureBuilder<List<AlertItem>>(
        future: sensorRepository.getAlerts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final alerts = snapshot.data!;
          if (alerts.isEmpty) return const Center(child: Text('No alerts'));
          return ListView.builder(
            itemCount: alerts.length,
            itemBuilder: (context, i) {
              final a = alerts[i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  leading: Icon(
                    Icons.warning_amber_rounded,
                    color: a.severity == 'High' ? Colors.red : Colors.orange,
                  ),
                  title: Text(a.message),
                  subtitle:
                      Text(TimeOfDay.fromDateTime(a.createdAt).format(context)),
                  trailing: a.isRead
                      ? null
                      : const Icon(Icons.circle, size: 10, color: Colors.blue),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
