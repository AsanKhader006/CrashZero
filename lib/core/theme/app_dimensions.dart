/// RoadSoS Dimension System
///
/// All spacing, sizing, and radius constants.
/// Touch targets are 48dp+ for emergency accessibility.
class AppDimensions {
  AppDimensions._();

  // ─── Spacing ────────────────────────────────────────────
  static const double spacing2 = 2;
  static const double spacing4 = 4;
  static const double spacing6 = 6;
  static const double spacing8 = 8;
  static const double spacing12 = 12;
  static const double spacing16 = 16;
  static const double spacing20 = 20;
  static const double spacing24 = 24;
  static const double spacing32 = 32;
  static const double spacing40 = 40;
  static const double spacing48 = 48;
  static const double spacing56 = 56;
  static const double spacing64 = 64;

  // ─── Border Radius ──────────────────────────────────────
  static const double radiusSmall = 8;
  static const double radiusMedium = 12;
  static const double radiusLarge = 16;
  static const double radiusXLarge = 24;
  static const double radiusRound = 100;

  // ─── Touch Targets (48dp minimum per accessibility) ────
  static const double touchTargetMin = 48;
  static const double touchTargetMedium = 56;
  static const double touchTargetLarge = 64;

  // ─── SOS Button ─────────────────────────────────────────
  static const double sosButtonSize = 140;
  static const double sosButtonIconSize = 48;
  static const double sosGlowRadius = 200;
  static const double sosCountdownSize = 200;

  // ─── Cards ──────────────────────────────────────────────
  static const double cardHeight = 100;
  static const double cardHeightLarge = 140;
  static const double serviceCardHeight = 90;
  
  // ─── Icons ──────────────────────────────────────────────
  static const double iconSmall = 16;
  static const double iconMedium = 24;
  static const double iconLarge = 32;
  static const double iconXLarge = 48;
  static const double iconCategoryCard = 36;

  // ─── Bottom Nav ─────────────────────────────────────────
  static const double bottomNavHeight = 72;
  static const double bottomNavIconSize = 26;

  // ─── AppBar ─────────────────────────────────────────────
  static const double appBarHeight = 60;

  // ─── Elevation / Blur ───────────────────────────────────
  static const double blurSigma = 10;
  static const double elevationLow = 2;
  static const double elevationMedium = 6;
  static const double elevationHigh = 12;

  // ─── Screen Padding ─────────────────────────────────────
  static const double screenPaddingH = 20;
  static const double screenPaddingV = 16;

  // ─── Animation Durations (ms) ───────────────────────────
  static const int animFast = 200;
  static const int animMedium = 400;
  static const int animSlow = 600;
  static const int animSplash = 3500;
  static const int animPulse = 1500;
  static const int sosCountdownSeconds = 10;
}
