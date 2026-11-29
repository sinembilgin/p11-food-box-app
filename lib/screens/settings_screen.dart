import 'package:material_ui/material_ui.dart';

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

  bool notificationsEnabled = true;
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

              // Device Information
              _buildCard(
                icon: Icons.devices_outlined,
                title: 'Device Information',
                children: [
                  _buildInfoRow('Device Name', 'Smart Food Box'),
                  const Divider(height: 24),
                  _buildInfoRow('Device ID', 'Not available'),
                  const Divider(height: 24),
                  _buildInfoRow('Firmware Version', 'Not available'),
                ],
              ),

              const SizedBox(height: 16),

              // Notification Settings
              _buildCard(
                icon: Icons.notifications_outlined,
                title: 'Notification Settings',
                children: [
                  Row(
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
                              'Notification preference (preview)',
                              style: TextStyle(
                                fontSize: 12,
                                color: secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: notificationsEnabled,
                        activeThumbColor: accentColor,
                        onChanged: (value) {
                          setState(() {
                            notificationsEnabled = value;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Connection Settings
              _buildCard(
                icon: Icons.wifi_outlined,
                title: 'Connection Settings',
                children: [
                  _buildInfoRow('Connection Status', 'Not available'),
                  const Divider(height: 24),
                  _buildInfoRow('Network', 'Not available'),
                ],
              ),

              const SizedBox(height: 16),

              // Preferences
              _buildCard(
                icon: Icons.tune_outlined,
                title: 'Preferences',
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Temperature Unit',
                          style: TextStyle(fontSize: 14, color: primaryText),
                        ),
                      ),
                      DropdownButton<bool>(
                        value: useCelsius,
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(
                            value: true,
                            child: Text('Celsius (°C)'),
                          ),
                          DropdownMenuItem(
                            value: false,
                            child: Text('Fahrenheit (°F)'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              useCelsius = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const Text(
                    'Local preference preview',
                    style: TextStyle(fontSize: 12, color: secondaryText),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // About Device
              _buildCard(
                icon: Icons.info_outline,
                title: 'About Device',
                children: [
                  const Text(
                    'Smart Food Storage Box',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'A smart food storage system designed to '
                    'monitor temperature, humidity and food '
                    'freshness conditions.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: secondaryText,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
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
