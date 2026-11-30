import 'package:flutter/material.dart';

class AppColors {
static const Color mainBackground = Color(0xFFF4F7FB);
static const Color cardBackground = Color(0xFFFFFFFF);
static const Color primaryText = Color(0xFF1F2937);
static const Color secondaryText = Color(0xFF64748B);
static const Color primaryBlue = Color(0xFF2563EB);
static const Color inactiveNavigation = Color(0xFF94A3B8);
static const Color connectedStatus = Color(0xFF16A34A);
static const Color warning = Color(0xFFF59E0B);
static const Color temperatureChart = Color(0xFF3B82F6);
static const Color humidityChart = Color(0xFF06B6D4);
static const Color divider = Color(0xFFE2E8F0);

// Food Freshness Status
static const Color freshBg = Color(0xFFDCFCE7);
static const Color freshText = Color(0xFF166534);
static const Color riskBg = Color(0xFFFEF3C7);
static const Color riskText = Color(0xFF92400E);
static const Color spoiledBg = Color(0xFFFEE2E2);
static const Color spoiledText = Color(0xFF991B1B);
}

class AppFontSizes {
static const double screenTitle = 24;
static const double sensorValue = 32;
static const double remainingFreshnessValue = 22;
static const double connectionStatus = 22;
static const double sectionTitle = 17;
static const double cardLabel = 14;
static const double description = 14;
static const double navigationLabel = 13;
static const double timestamp = 12;
}

class AppLayout {
static const double horizontalMargin = 24;
static const double cardSpacing = 16;
static const double cardCornerRadius = 16;

static const double cardWidth = 364;
static const double temperatureCardHeight = 115;
static const double humidityCardHeight = 115;
static const double freshnessCardHeight = 230;
static const double connectionCardHeight = 110;
}

ThemeData buildAppTheme() {
return ThemeData(
useMaterial3: true,
scaffoldBackgroundColor: AppColors.mainBackground,
colorScheme: ColorScheme.fromSeed(
  seedColor: AppColors.primaryBlue,
  surface: AppColors.cardBackground,
  onSurface: AppColors.primaryText,
),
dividerColor: AppColors.divider,
);
}
