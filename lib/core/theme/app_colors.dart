import 'package:flutter/material.dart';

/// RoadSoS Color System
/// 
/// Designed for emergency situations with:
/// - High contrast for visibility in stress/low-light
/// - Category-specific colors for instant recognition
/// - Semantic colors for status communication
class AppColors {
  AppColors._();

  // ─── Base ───────────────────────────────────────────────
  static const Color background = Color(0xFF0A0E14);
  static const Color surface = Color(0xFF141A22);
  static const Color surfaceLight = Color(0xFF1C2430);
  static const Color surfaceElevated = Color(0xFF243040);

  // ─── Primary (SOS Red) ──────────────────────────────────
  static const Color primary = Color(0xFFFF1744);
  static const Color primaryDark = Color(0xFFD50000);
  static const Color primaryGlow = Color(0x4DFF1744); // 30% opacity
  static const Color primarySurface = Color(0x1AFF1744); // 10% opacity

  // ─── Category Colors ────────────────────────────────────
  static const Color ambulance = Color(0xFFFF5252);
  static const Color police = Color(0xFF448AFF);
  static const Color hospital = Color(0xFF69F0AE);
  static const Color towing = Color(0xFFFFD740);
  static const Color puncture = Color(0xFFFF9100);
  static const Color showroom = Color(0xFF7C4DFF);

  // Category color with surface variant (10% opacity backgrounds)
  static const Color ambulanceSurface = Color(0x1AFF5252);
  static const Color policeSurface = Color(0x1A448AFF);
  static const Color hospitalSurface = Color(0x1A69F0AE);
  static const Color towingSurface = Color(0x1AFFD740);
  static const Color punctureSurface = Color(0x1AFF9100);
  static const Color showroomSurface = Color(0x1A7C4DFF);

  // ─── Text ───────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFF9E9E9E);
  static const Color textTertiary = Color(0xFF616161);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ─── Semantic ───────────────────────────────────────────
  static const Color success = Color(0xFF00E676);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFFF1744);
  static const Color info = Color(0xFF29B6F6);

  // ─── Borders & Dividers ─────────────────────────────────
  static const Color border = Color(0x14FFFFFF); // 8% white
  static const Color borderLight = Color(0x0AFFFFFF); // 4% white
  static const Color divider = Color(0x1FFFFFFF); // 12% white

  // ─── Gradients ──────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFF1744), Color(0xFFD50000)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFF0A0E14), Color(0xFF050709)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const RadialGradient sosGlow = RadialGradient(
    colors: [Color(0x4DFF1744), Color(0x00FF1744)],
    radius: 0.8,
  );

  /// Get category color by service type
  static Color getCategoryColor(String type) {
    switch (type.toLowerCase()) {
      case 'ambulance':
        return ambulance;
      case 'police':
        return police;
      case 'hospital':
      case 'trauma_center':
        return hospital;
      case 'towing':
        return towing;
      case 'puncture':
        return puncture;
      case 'showroom':
        return showroom;
      default:
        return primary;
    }
  }

  /// Get category surface color by service type
  static Color getCategorySurface(String type) {
    switch (type.toLowerCase()) {
      case 'ambulance':
        return ambulanceSurface;
      case 'police':
        return policeSurface;
      case 'hospital':
      case 'trauma_center':
        return hospitalSurface;
      case 'towing':
        return towingSurface;
      case 'puncture':
        return punctureSurface;
      case 'showroom':
        return showroomSurface;
      default:
        return primarySurface;
    }
  }
}
