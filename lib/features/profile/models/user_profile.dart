class UserProfile {
  final String id;
  final String name;
  final String phone;
  final String? homeLatitude;
  final String? homeLongitude;

  UserProfile({
    required this.id,
    required this.name,
    required this.phone,
    this.homeLatitude,
    this.homeLongitude,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'phone': phone,
    'homeLatitude': homeLatitude,
    'homeLongitude': homeLongitude,
  };

  factory UserProfile.fromMap(Map<dynamic, dynamic> map) => UserProfile(
    id: map['id'] as String? ?? '',
    name: map['name'] as String? ?? '',
    phone: map['phone'] as String? ?? '',
    homeLatitude: map['homeLatitude'] as String?,
    homeLongitude: map['homeLongitude'] as String?,
  );
}
