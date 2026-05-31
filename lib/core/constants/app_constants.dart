/// RoadSoS Global Constants
class AppConstants {
  AppConstants._();

  // ─── App Info ───────────────────────────────────────────
  static const String appName = 'RoadSoS';
  static const String appTagline = 'Your Lifeline on the Road';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';

  // ─── Offline Cache ──────────────────────────────────────
  static const int maxCacheSizeMB = 500;
  static const int cacheExpirationDays = 30;
  static const int serviceSearchRadiusKm = 50;
  static const int syncIntervalHours = 168; // 7 days

  // ─── SOS ────────────────────────────────────────────────
  static const int sosCountdownSeconds = 10;
  static const int minEmergencyContacts = 3;
  static const int maxEmergencyContacts = 10;
  static const int locationUpdateIntervalMs = 5000;
  static const int sosLocationTrackingIntervalMs = 3000;

  // ─── Search ─────────────────────────────────────────────
  static const List<double> distanceFilters = [1.0, 5.0, 10.0, 25.0];
  static const double defaultSearchRadius = 10.0; // km
  static const int searchDebounceMs = 300;
  static const int maxSearchResults = 50;

  // ─── Hive Boxes ─────────────────────────────────────────
  static const String hiveUserBox = 'user_profile';
  static const String hiveMedicalBox = 'medical_info';
  static const String hiveContactsBox = 'emergency_contacts';
  static const String hiveSettingsBox = 'app_settings';
  static const String hiveOnboardingBox = 'onboarding';
  static const String hiveSyncBox = 'sync_meta';
  static const String hiveBookmarksBox = 'bookmarks';

  // ─── SQLite ─────────────────────────────────────────────
  static const String sqliteDbName = 'road_sos.db';
  static const int sqliteDbVersion = 2;

  // ─── Service Categories ─────────────────────────────────
  static const List<String> serviceCategories = [
    'hospital',
    'ambulance',
    'police',
    'towing',
    'puncture',
    'showroom',
    'trauma_center',
  ];

  static const Map<String, String> categoryLabels = {
    'hospital': 'Hospital',
    'ambulance': 'Ambulance',
    'police': 'Police',
    'towing': 'Towing',
    'puncture': 'Puncture Shop',
    'showroom': 'Showroom',
    'trauma_center': 'Trauma Center',
  };

  static const Map<String, String> categoryIcons = {
    'hospital': '🏥',
    'ambulance': '🚑',
    'police': '🚔',
    'towing': '🚗',
    'puncture': '🔧',
    'showroom': '🏪',
    'trauma_center': '⛑️',
  };

  // ─── Settings Defaults ──────────────────────────────────
  static const String defaultCountry = 'IN';
  static const String defaultLanguage = 'en';
  static const bool defaultAutoRecord = false;
  static const bool defaultIncludeMedical = true;
  static const int defaultCountdownDuration = 10;
}
