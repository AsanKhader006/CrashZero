import 'dart:convert';
import 'package:uuid/uuid.dart';

class SosAlert {
  final String id;
  final String userId;
  final double latitude;
  final double longitude;
  final String address;
  final int timestamp;
  final List<String> contactsNotified;
  final String status; // pending, synced
  final int synced; // 0 = false, 1 = true

  SosAlert({
    required this.id,
    required this.userId,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.timestamp,
    required this.contactsNotified,
    required this.status,
    required this.synced,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'user_id': userId,
    'latitude': latitude,
    'longitude': longitude,
    'address': address,
    'timestamp': timestamp,
    'contacts_json': jsonEncode(contactsNotified),
    'status': status,
    'synced': synced,
  };

  factory SosAlert.fromMap(Map<String, dynamic> map) {
    List<String> contacts = [];
    if (map['contacts_json'] != null) {
      try {
        contacts = List<String>.from(jsonDecode(map['contacts_json'] as String) as List);
      } catch (e) {
        contacts = [];
      }
    }
    return SosAlert(
      id: map['id'] as String? ?? const Uuid().v4(),
      userId: map['user_id'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      address: map['address'] as String? ?? '',
      timestamp: map['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      contactsNotified: contacts,
      status: map['status'] as String? ?? 'pending',
      synced: map['synced'] as int? ?? 0,
    );
  }
}
