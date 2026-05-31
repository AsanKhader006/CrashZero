/// RoadSoS Emergency Numbers Database
///
/// Country-specific emergency service numbers.
/// Auto-detected from GPS or manually selected.
class EmergencyNumbers {
  EmergencyNumbers._();

  static const Map<String, CountryEmergencyData> countries = {
    'IN': CountryEmergencyData(
      countryCode: 'IN',
      countryName: 'India',
      flag: '🇮🇳',
      universalEmergency: '112',
      numbers: [
        EmergencyNumber(name: 'Universal Emergency', number: '112', type: EmergencyType.universal),
        EmergencyNumber(name: 'Ambulance (GVK EMRI)', number: '108', type: EmergencyType.ambulance),
        EmergencyNumber(name: 'Women Helpline', number: '1091', type: EmergencyType.police),
        EmergencyNumber(name: 'Fire', number: '101', type: EmergencyType.fire),
        EmergencyNumber(name: 'Police', number: '100', type: EmergencyType.police),
        EmergencyNumber(name: 'Ambulance', number: '102', type: EmergencyType.ambulance),
        EmergencyNumber(name: 'Road Accident Emergency', number: '1073', type: EmergencyType.roadAccident),
        EmergencyNumber(name: 'Highway Patrol', number: '1033', type: EmergencyType.police),
      ],
      supportedLanguages: ['en', 'hi', 'ta'],
    ),
    'US': CountryEmergencyData(
      countryCode: 'US',
      countryName: 'United States',
      flag: '🇺🇸',
      universalEmergency: '911',
      numbers: [
        EmergencyNumber(name: 'Emergency (Police/Fire/EMS)', number: '911', type: EmergencyType.universal),
        EmergencyNumber(name: 'Roadside Assistance (AAA)', number: '1-800-222-4357', type: EmergencyType.towing),
        EmergencyNumber(name: 'Poison Control', number: '1-800-222-1222', type: EmergencyType.medical),
        EmergencyNumber(name: 'Highway Patrol', number: '*55', type: EmergencyType.police),
      ],
      supportedLanguages: ['en', 'es'],
    ),
    'GB': CountryEmergencyData(
      countryCode: 'GB',
      countryName: 'United Kingdom',
      flag: '🇬🇧',
      universalEmergency: '999',
      numbers: [
        EmergencyNumber(name: 'Emergency Services', number: '999', type: EmergencyType.universal),
        EmergencyNumber(name: 'EU Emergency', number: '112', type: EmergencyType.universal),
        EmergencyNumber(name: 'Non-Emergency Police', number: '101', type: EmergencyType.police),
        EmergencyNumber(name: 'NHS Health', number: '111', type: EmergencyType.medical),
      ],
      supportedLanguages: ['en'],
    ),
    'AE': CountryEmergencyData(
      countryCode: 'AE',
      countryName: 'United Arab Emirates',
      flag: '🇦🇪',
      universalEmergency: '999',
      numbers: [
        EmergencyNumber(name: 'Police', number: '999', type: EmergencyType.police),
        EmergencyNumber(name: 'Ambulance', number: '998', type: EmergencyType.ambulance),
        EmergencyNumber(name: 'Fire', number: '997', type: EmergencyType.fire),
        EmergencyNumber(name: 'Coast Guard', number: '996', type: EmergencyType.universal),
      ],
      supportedLanguages: ['en', 'ar'],
    ),
    'AU': CountryEmergencyData(
      countryCode: 'AU',
      countryName: 'Australia',
      flag: '🇦🇺',
      universalEmergency: '000',
      numbers: [
        EmergencyNumber(name: 'Emergency Services', number: '000', type: EmergencyType.universal),
        EmergencyNumber(name: 'Mobile Emergency', number: '112', type: EmergencyType.universal),
        EmergencyNumber(name: 'Police Assistance', number: '131 444', type: EmergencyType.police),
        EmergencyNumber(name: 'Health Direct', number: '1800 022 222', type: EmergencyType.medical),
      ],
      supportedLanguages: ['en'],
    ),
    'EU': CountryEmergencyData(
      countryCode: 'EU',
      countryName: 'Europe (General)',
      flag: '🇪🇺',
      universalEmergency: '112',
      numbers: [
        EmergencyNumber(name: 'European Emergency', number: '112', type: EmergencyType.universal),
      ],
      supportedLanguages: ['en'],
    ),
  };

  /// Get emergency data for a country code (ISO 3166-1 alpha-2)
  static CountryEmergencyData? getCountryData(String countryCode) {
    return countries[countryCode.toUpperCase()];
  }

  /// Get the universal emergency number for a country
  static String getEmergencyNumber(String countryCode) {
    return countries[countryCode.toUpperCase()]?.universalEmergency ?? '112';
  }

  /// Get all supported country codes
  static List<String> get supportedCountries => countries.keys.toList();
}

enum EmergencyType {
  universal,
  police,
  ambulance,
  fire,
  medical,
  roadAccident,
  towing,
}

class EmergencyNumber {
  final String name;
  final String number;
  final EmergencyType type;

  const EmergencyNumber({
    required this.name,
    required this.number,
    required this.type,
  });

  Map<String, dynamic> toMap() => {
    'name': name,
    'number': number,
    'type': type.name,
  };

  factory EmergencyNumber.fromMap(Map<String, dynamic> map) => EmergencyNumber(
    name: map['name'] as String,
    number: map['number'] as String,
    type: EmergencyType.values.firstWhere(
      (e) => e.name == map['type'],
      orElse: () => EmergencyType.universal,
    ),
  );
}

class CountryEmergencyData {
  final String countryCode;
  final String countryName;
  final String flag;
  final String universalEmergency;
  final List<EmergencyNumber> numbers;
  final List<String> supportedLanguages;

  const CountryEmergencyData({
    required this.countryCode,
    required this.countryName,
    required this.flag,
    required this.universalEmergency,
    required this.numbers,
    required this.supportedLanguages,
  });
}
