import 'dart:convert';

class EmergencyService {
  final String id;
  final String name;
  final String type; // hospital, police, ambulance, towing, puncture, showroom
  final double latitude;
  final double longitude;
  final String phone;
  final String address;
  final double rating;
  final Map<String, dynamic> hours;
  final List<String> facilities;
  final List<String> languages;
  final String country;
  final String region;
  final String city;
  final int lastUpdated;

  EmergencyService({
    required this.id,
    required this.name,
    required this.type,
    required this.latitude,
    required this.longitude,
    required this.phone,
    required this.address,
    required this.rating,
    required this.hours,
    required this.facilities,
    required this.languages,
    required this.country,
    required this.region,
    required this.city,
    required this.lastUpdated,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'type': type,
    'latitude': latitude,
    'longitude': longitude,
    'phone': phone,
    'address': address,
    'rating': rating,
    'hours': jsonEncode(hours),
    'facilities': jsonEncode(facilities),
    'languages': jsonEncode(languages),
    'country': country,
    'region': region,
    'city': city,
    'last_updated': lastUpdated,
  };

  factory EmergencyService.fromMap(Map<String, dynamic> map) {
    Map<String, dynamic> parsedHours = {};
    if (map['hours'] != null) {
      try {
        parsedHours = map['hours'] is String
            ? jsonDecode(map['hours'] as String) as Map<String, dynamic>
            : map['hours'] as Map<String, dynamic>;
      } catch (e) {
        parsedHours = {};
      }
    }

    List<String> parsedFacilities = [];
    if (map['facilities'] != null) {
      try {
        parsedFacilities = map['facilities'] is String
            ? List<String>.from(jsonDecode(map['facilities'] as String) as List)
            : List<String>.from(map['facilities'] as List);
      } catch (e) {
        parsedFacilities = [];
      }
    }

    List<String> parsedLanguages = [];
    if (map['languages'] != null) {
      try {
        parsedLanguages = map['languages'] is String
            ? List<String>.from(jsonDecode(map['languages'] as String) as List)
            : List<String>.from(map['languages'] as List);
      } catch (e) {
        parsedLanguages = [];
      }
    }

    return EmergencyService(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      type: map['type'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      phone: map['phone'] as String? ?? '',
      address: map['address'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      hours: parsedHours,
      facilities: parsedFacilities,
      languages: parsedLanguages,
      country: map['country'] as String? ?? '',
      region: map['region'] as String? ?? '',
      city: map['city'] as String? ?? '',
      lastUpdated: map['last_updated'] as int? ?? 0,
    );
  }
}
