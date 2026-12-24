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
  bool _markingAll = false;
  final Set<int> _markingIds = <int>{};

  @override
  void initState() {
    super.initState();
    _alertsFuture = _loadAndNotify();
  }

  Future<List<AlertItem>> _loadAndNotify() async {
    final alerts = await sensorRepository.getAlerts();
    for (final a in alerts) {
      if (!a.isRead) {
        final title = a.severity == 'High'
            ? 'Critical Food Box Alert'
            : 'Food Box Warning';
        await NotificationService.showAlertOnce(a.id, title, a.message);
      }
    }
    return alerts;
  }

  Future<void> _markSingleRead(AlertItem alert) async {
    if (alert.isRead || _markingIds.contains(alert.id)) return;
    setState(() => _markingIds.add(alert.id));
    try {
      await sensorRepository.markAlertAsRead(alert.id);
      await _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to mark alert as read: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _markingIds.remove(alert.id));
      }
    }
  }

  Future<void> _markAllRead() async {
    if (_markingAll) return;
    setState(() => _markingAll = true);
    try {
      await sensorRepository.markAllAlertsAsRead();
      await _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to mark all as read: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _markingAll = false);
      }
    }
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
        toolbarHeight: 88,
        actions: [
          TextButton(
            onPressed: _markingAll ? null : _markAllRead,
            child: _markingAll
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Mark all'),
          ),
          const SizedBox(width: 8),
        ],
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Alerts',
              style: TextStyle(
                fontSize: AppFontSizes.screenTitle,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryText,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Monitor your food storage alerts',
              style: TextStyle(
                fontSize: AppFontSizes.description,
                fontWeight: FontWeight.normal,
                color: AppColors.secondaryText,
              ),
            ),
          ],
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
                    constraints: const BoxConstraints(
                      maxWidth: AppLayout.cardWidth,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(
                          AppLayout.cardCornerRadius,
                        ),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isHigh
                                ? AppColors.spoiledBg
                                : AppColors.riskBg,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.warning_amber_rounded,
                            size: 24,
                            color: isHigh
                                ? AppColors.spoiledText
                                : AppColors.riskText,
                          ),
                        ),
                        title: Text(
                          a.message,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.primaryText,
                          ),
                        ),
                        subtitle: Text(
                          TimeOfDay.fromDateTime(a.createdAt.toLocal())
                              .format(context),
                          style: const TextStyle(
                            fontSize: AppFontSizes.description,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        trailing: a.isRead
                            ? null
                            : (_markingIds.contains(a.id)
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : IconButton(
                                    tooltip: 'Mark as read',
                                    icon: const Icon(
                                      Icons.done_all,
                                      color: AppColors.primaryBlue,
                                    ),
                                    onPressed: () => _markSingleRead(a),
                                  )),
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
