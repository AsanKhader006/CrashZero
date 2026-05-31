import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../database/hive_boxes.dart';

final localizationProvider = StateNotifierProvider<LocalizationNotifier, Map<String, String>>((ref) {
  return LocalizationNotifier();
});

class LocalizationNotifier extends StateNotifier<Map<String, String>> {
  LocalizationNotifier() : super(_englishStrings) {
    _loadLanguage();
    // Listen to changes in the settings box
    HiveBoxes.settingsBox.listenable(keys: ['language']).addListener(_loadLanguage);
  }

  void _loadLanguage() {
    final langCode = HiveBoxes.settingsBox.get('language', defaultValue: 'en') as String;
    if (langCode == 'hi') {
      state = _hindiStrings;
    } else if (langCode == 'ta') {
      state = _tamilStrings;
    } else {
      state = _englishStrings;
    }
  }

  static const Map<String, String> _englishStrings = {
    'nav_home': 'Home',
    'nav_search': 'Search',
    'nav_guide': 'Guide',
    'nav_profile': 'Profile',
    'app_title': 'CrashZero',
    'sos_button': 'SOS',
    'emergency_ai': 'Emergency AI',
  };

  static const Map<String, String> _hindiStrings = {
    'nav_home': 'होम',
    'nav_search': 'खोजें',
    'nav_guide': 'मार्गदर्शक',
    'nav_profile': 'प्रोफ़ाइल',
    'app_title': 'क्रैशज़ीरो',
    'sos_button': 'आपातकाल (SOS)',
    'emergency_ai': 'आपातकालीन AI',
  };

  static const Map<String, String> _tamilStrings = {
    'nav_home': 'முகப்பு',
    'nav_search': 'தேடல்',
    'nav_guide': 'வழிகாட்டி',
    'nav_profile': 'சுயவிவரம்',
    'app_title': 'க்ராஷ்ஜீரோ',
    'sos_button': 'அவசரம் (SOS)',
    'emergency_ai': 'அவசர AI',
  };
}
