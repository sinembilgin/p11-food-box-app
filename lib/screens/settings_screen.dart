import 'package:flutter/material.dart';

import '../data/api_config.dart';
import '../data/api_sensor_repository.dart';
import '../data/sensor_repository.dart';
import '../logic/app_state.dart';
import '../services/notification_service.dart';
import '../theme/app_design.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _savingNotificationPreference = false;

  Future<void> _updateNotificationPreference(bool value) async {
    if (_savingNotificationPreference) return;

    setState(() {
      _savingNotificationPreference = true;
    });

    try {
      await setNotificationPreference(value);

      if (value) {
        await NotificationService.init();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save notification preference.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _savingNotificationPreference = false;
        });
      }
    }
  }

  Future<void> _editBaseUrl(BuildContext context) async {
    final controller = TextEditingController(text: ApiConfig.baseUrl);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Backend API address'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          autocorrect: false,
          decoration: const InputDecoration(
            hintText: 'http://192.168.1.117:5020',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      await ApiConfig.setBaseUrl(result);
      final repo = sensorRepository;
      if (repo is ApiSensorRepository) {
        repo.resetToken();
      }
      if (mounted) {
        setState(() {});
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved. Pull down to refresh.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppLayout.horizontalMargin),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppLayout.cardWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: AppFontSizes.screenTitle,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Manage your device and preferences',
                    style: TextStyle(
                      fontSize: AppFontSizes.description,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildCard(
                    icon: Icons.devices_outlined,
                    title: 'Device Information',
                    children: [
                      _buildInfoRow('Device Name', 'Smart Food Box'),
                      const Divider(height: 24, color: AppColors.divider),
                      _buildInfoRow('Device ID', ApiConfig.deviceCode),
                      const Divider(height: 24, color: AppColors.divider),
                      const Text(
                        'Backend API',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => _editBaseUrl(context),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.mainBackground,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  ApiConfig.baseUrl,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: AppColors.secondaryText,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppLayout.cardSpacing),
                  _buildCard(
                    icon: Icons.notifications_outlined,
                    title: 'Notification Settings',
                    children: [
                      ValueListenableBuilder<bool>(
                        valueListenable: notificationsEnabled,
                        builder: (context, enabled, _) {
                          return Row(
                            children: [
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Push Notifications',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.primaryText,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Alert on Risk or Spoiled status',
                                      style: TextStyle(
                                        fontSize: AppFontSizes.description,
                                        color: AppColors.secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: enabled,
                                activeThumbColor: AppColors.primaryBlue,
                                onChanged: _savingNotificationPreference
                                    ? null
                                    : _updateNotificationPreference,
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
              Icon(icon, color: AppColors.primaryBlue, size: 22),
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
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.secondaryText,
            ),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.primaryText,
            ),
          ),
        ),
      ],
    );
  }
}
