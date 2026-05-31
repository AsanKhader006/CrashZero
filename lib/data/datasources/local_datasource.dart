import 'dart:convert';
import 'package:flutter/services.dart';
import '../../core/database/local_database.dart';
import '../../core/database/hive_boxes.dart';
import '../../features/search/models/emergency_service.dart';
import '../../features/sos/models/sos_alert.dart';

class LocalDatasource {
  final LocalDatabase _sqliteDb = LocalDatabase.instance;

  /// Check if the local database has been seeded
  bool isDbSeeded() {
    return HiveBoxes.syncBox.get('db_seeded', defaultValue: false) as bool;
  }

  /// Mark local database as seeded
  Future<void> setDbSeeded(bool seeded) async {
    await HiveBoxes.syncBox.put('db_seeded', seeded);
  }

  /// Read JSON asset and seed into SQLite
  Future<void> seedDatabaseFromAssets() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/emergency_services.json');
      final List<dynamic> jsonList = jsonDecode(jsonString) as List;
      
      final List<Map<String, dynamic>> services = jsonList.map((item) {
        final Map<String, dynamic> rawMap = Map<String, dynamic>.from(item as Map);
        
        // Re-format complex types into strings for SQLite
        return {
          'id': rawMap['id'],
          'name': rawMap['name'],
          'type': rawMap['type'],
          'latitude': rawMap['latitude'],
          'longitude': rawMap['longitude'],
          'phone': rawMap['phone'],
          'address': rawMap['address'],
          'rating': rawMap['rating'],
          'hours': jsonEncode(rawMap['hours']),
          'facilities': jsonEncode(rawMap['facilities']),
          'languages': jsonEncode(rawMap['languages']),
          'country': rawMap['country'],
          'region': rawMap['region'],
          'city': rawMap['city'],
          'last_updated': rawMap['last_updated'],
        };
      }).toList();

      await _sqliteDb.insertServices(services);
      await setDbSeeded(true);
    } catch (e) {
      // Handle asset load gracefully or log
    }
  }

  /// Get nearby emergency services
  Future<List<EmergencyService>> getNearbyServices({
    required double latitude,
    required double longitude,
    required String category,
    required double radiusInKm,
    String? searchQuery,
  }) async {
    final rawServices = await _sqliteDb.getNearbyServices(
      latitude: latitude,
      longitude: longitude,
      category: category,
      radiusInKm: radiusInKm,
      searchQuery: searchQuery,
    );

    return rawServices.map((map) => EmergencyService.fromMap(map)).toList();
  }

  // Bookmarks
  Future<void> saveBookmark(String serviceId) async {
    await _sqliteDb.addBookmark(serviceId);
  }

  Future<void> removeBookmark(String serviceId) async {
    await _sqliteDb.removeBookmark(serviceId);
  }

  Future<List<String>> getBookmarkedServiceIds() async {
    return await _sqliteDb.getBookmarkedIds();
  }

  Future<List<EmergencyService>> getBookmarkedServices() async {
    final raw = await _sqliteDb.getBookmarkedServices();
    return raw.map((map) => EmergencyService.fromMap(map)).toList();
  }

  // SOS Queue
  Future<void> queueSosAlert(SosAlert alert) async {
    await _sqliteDb.queueSosAlert(alert.toMap());
  }

  Future<List<SosAlert>> getUnsyncedSosAlerts() async {
    final raw = await _sqliteDb.getUnsyncedSosAlerts();
    return raw.map((map) => SosAlert.fromMap(map)).toList();
  }

  Future<void> markSosAlertSynced(String alertId) async {
    await _sqliteDb.markSosAlertSynced(alertId);
  }
}
