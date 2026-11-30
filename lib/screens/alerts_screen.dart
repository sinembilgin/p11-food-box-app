import 'package:flutter/material.dart';

import '../data/sensor_repository.dart';
import '../models/alert_item.dart';
import '../services/notification_service.dart';
import '../theme/app_design.dart';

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
  backgroundColor: AppColors.mainBackground,
  appBar: AppBar(
    backgroundColor: AppColors.mainBackground,
    surfaceTintColor: Colors.transparent,
    title: const Text(
      'Alerts',
      style: TextStyle(
        fontSize: AppFontSizes.screenTitle,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryText,
      ),
    ),
  ),
  body: FutureBuilder<List<AlertItem>>(
    future: _alertsFuture,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(AppLayout.horizontalMargin),
            child: Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(
                fontSize: AppFontSizes.description,
                color: AppColors.spoiledText,
              ),
            ),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        );
      }
      final alerts = snapshot.data!;
      if (alerts.isEmpty) {
        return RefreshIndicator(
          color: AppColors.primaryBlue,
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppLayout.horizontalMargin),
            children: const [
              SizedBox(height: 220),
              Center(
                child: Text(
                  'No alerts',
                  style: TextStyle(
                    fontSize: AppFontSizes.description,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
            ],
          ),
        );
      }
      return RefreshIndicator(
        color: AppColors.primaryBlue,
        onRefresh: _refresh,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppLayout.horizontalMargin),
          itemCount: alerts.length,
          separatorBuilder: (_, _) =>
              const SizedBox(height: AppLayout.cardSpacing),
          itemBuilder: (context, i) {
            final a = alerts[i];
            final isHigh = a.severity == 'High';
            return Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppLayout.cardWidth),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius:
                        BorderRadius.circular(AppLayout.cardCornerRadius),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: ListTile(
                    leading: Icon(
                      Icons.warning_amber_rounded,
                      color: isHigh
                          ? AppColors.spoiledText
                          : AppColors.warning,
                    ),
                    title: Text(
                      a.message,
                      style: const TextStyle(
                        fontSize: AppFontSizes.cardLabel,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primaryText,
                      ),
                    ),
                    subtitle: Text(
                      TimeOfDay.fromDateTime(a.createdAt).format(context),
                      style: const TextStyle(
                        fontSize: AppFontSizes.timestamp,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    trailing: a.isRead
                        ? null
                        : const Icon(
                            Icons.circle,
                            size: 10,
                            color: AppColors.primaryBlue,
                          ),
                  ),
                ),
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
