import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';

class HiveBoxes {
  HiveBoxes._();

  /// Initialize all required Hive boxes
  static Future<void> init() async {
    await Hive.initFlutter();

    // Open boxes for caching user/preferences/etc
    await Hive.openBox(AppConstants.hiveUserBox);
    await Hive.openBox(AppConstants.hiveMedicalBox);
    await Hive.openBox(AppConstants.hiveContactsBox);
    await Hive.openBox(AppConstants.hiveSettingsBox);
    await Hive.openBox(AppConstants.hiveOnboardingBox);
    await Hive.openBox(AppConstants.hiveSyncBox);
  }

  static Box get userBox => Hive.box(AppConstants.hiveUserBox);
  static Box get medicalBox => Hive.box(AppConstants.hiveMedicalBox);
  static Box get contactsBox => Hive.box(AppConstants.hiveContactsBox);
  static Box get settingsBox => Hive.box(AppConstants.hiveSettingsBox);
  static Box get onboardingBox => Hive.box(AppConstants.hiveOnboardingBox);
  static Box get syncBox => Hive.box(AppConstants.hiveSyncBox);

  /// Clear all Hive boxes (for user data reset/GDPR)
  static Future<void> clearAll() async {
    await userBox.clear();
    await medicalBox.clear();
    await contactsBox.clear();
    await settingsBox.clear();
    await onboardingBox.clear();
    await syncBox.clear();
  }
}
