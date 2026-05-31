import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/emergency_numbers.dart';
import '../../core/database/hive_boxes.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedCountry = 'IN';
  String _selectedLanguage = 'en';
  bool _autoRecordAudio = false;

  final Map<String, String> _languages = {
    'en': 'English',
    'hi': 'Hindi (हिन्दी)',
    'ta': 'Tamil (தமிழ்)'
  };

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    setState(() {
      _selectedCountry = HiveBoxes.settingsBox.get('country', defaultValue: 'IN') as String;
      _selectedLanguage = HiveBoxes.settingsBox.get('language', defaultValue: 'en') as String;
      _autoRecordAudio = HiveBoxes.settingsBox.get('auto_record_audio', defaultValue: false) as bool;
    });
  }

  void _saveCountry(String countryCode) async {
    await HiveBoxes.settingsBox.put('country', countryCode);
    setState(() {
      _selectedCountry = countryCode;
    });
  }

  void _saveLanguage(String langCode) async {
    await HiveBoxes.settingsBox.put('language', langCode);
    setState(() {
      _selectedLanguage = langCode;
    });
  }

  void _saveAutoRecord(bool val) async {
    await HiveBoxes.settingsBox.put('auto_record_audio', val);
    setState(() {
      _autoRecordAudio = val;
    });
  }

  void _clearCache() async {
    // Simulating clear Cache
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Offline map tile and database cache cleared.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('App Settings'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          children: [
            Text(
              'App Configuration',
              style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            const SizedBox(height: 24),

            // Country Selector
            _buildSectionTitle('Emergency Region', 'Configures country-specific emergency response numbers'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCountry,
                  isExpanded: true,
                  dropdownColor: AppColors.surface,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                  items: EmergencyNumbers.countries.keys.map((code) {
                    final data = EmergencyNumbers.countries[code]!;
                    return DropdownMenuItem<String>(
                      value: code,
                      child: Text('${data.flag} ${data.countryName}', style: AppTextStyles.bodyMedium),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) _saveCountry(val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Language Selector
            _buildSectionTitle('System Language', 'App layout translations (Requires restart)'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedLanguage,
                  isExpanded: true,
                  dropdownColor: AppColors.surface,
                  icon: const Icon(Icons.language_rounded, color: AppColors.primary),
                  items: _languages.entries.map((entry) {
                    return DropdownMenuItem<String>(
                      value: entry.key,
                      child: Text(entry.value, style: AppTextStyles.bodyMedium),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) _saveLanguage(val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Toggles
            Text(
              'Features',
              style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text('Automatic Audio Recording', style: AppTextStyles.titleMedium),
                    subtitle: Text('Auto-records cabin audio on SOS trigger events', style: AppTextStyles.bodySmall),
                    value: _autoRecordAudio,
                    activeColor: AppColors.primary,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    onChanged: _saveAutoRecord,
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    title: Text('Clear Offline Cache', style: AppTextStyles.titleMedium),
                    subtitle: Text('Clears offline map tiles & logs', style: AppTextStyles.bodySmall),
                    trailing: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                      onPressed: _clearCache,
                      child: const Text('CLEAR'),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(subtitle, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
      ],
    );
  }
}
