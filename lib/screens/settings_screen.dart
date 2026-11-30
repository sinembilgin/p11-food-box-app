import 'package:flutter/material.dart';

import '../data/api_config.dart';
import '../logic/app_state.dart';
import '../services/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color backgroundColor = Color(0xFFF4F7FB);
  static const Color primaryText = Color(0xFF1F2937);
  static const Color secondaryText = Color(0xFF64748B);
  static const Color accentColor = Color(0xFF3B82F6);

  bool useCelsius = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Settings',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: primaryText,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Manage your device and preferences',
                style: TextStyle(fontSize: 14, color: secondaryText),
              ),
              const SizedBox(height: 24),
              _buildCard(
                icon: Icons.devices_outlined,
                title: 'Device Information',
                children: [
                  _buildInfoRow('Device Name', 'Smart Food Box'),
                  const Divider(height: 24),
                  _buildInfoRow('Device ID', ApiConfig.deviceCode),
                  const Divider(height: 24),
                  _buildInfoRow('Backend API', ApiConfig.baseUrl),
                ],
              ),
              const SizedBox(height: 16),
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
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: primaryText,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Alert on Risk or Spoiled status',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: enabled,
                            activeThumbColor: accentColor,
                            onChanged: (value) async {
                              notificationsEnabled.value = value;
                              if (value) {
                                await NotificationService.init();
                              }
                            },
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: primaryText,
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
            style: const TextStyle(fontSize: 14, color: secondaryText),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: primaryText,
            ),
          ),
        ),
      ],
    );
  }
}
