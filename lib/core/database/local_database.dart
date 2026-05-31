import 'dart:math';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../constants/app_constants.dart';

class LocalDatabase {
  LocalDatabase._();

  static final LocalDatabase instance = LocalDatabase._();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.sqliteDbName);

    return await openDatabase(
      path,
      version: AppConstants.sqliteDbVersion,
      onCreate: _createDb,
      onUpgrade: _upgradeDb,
    );
  }

  Future<void> _createDb(Database db, int version) async {
    // Create emergency services table
    await db.execute('''
      CREATE TABLE emergency_services (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        phone TEXT,
        address TEXT,
        rating REAL,
        hours TEXT,
        facilities TEXT,
        languages TEXT,
        country TEXT,
        region TEXT,
        city TEXT,
        last_updated INTEGER
      )
    ''');

    // Create sync queue table
    await db.execute('''
      CREATE TABLE sos_queue (
        id TEXT PRIMARY KEY,
        user_id TEXT,
        latitude REAL,
        longitude REAL,
        address TEXT,
        timestamp INTEGER,
        contacts_json TEXT,
        status TEXT,
        synced INTEGER DEFAULT 0
      )
    ''');

    // Create bookmarks table
    await db.execute('''
      CREATE TABLE bookmarks (
        service_id TEXT PRIMARY KEY,
        created_at INTEGER
      )
    ''');
    
    await _createV2Tables(db);
  }

  Future<void> _upgradeDb(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createV2Tables(db);
    }
  }

  Future<void> _createV2Tables(Database db) async {
    await db.execute('''
      CREATE TABLE accident_photos (
        id TEXT PRIMARY KEY,
        file_path TEXT NOT NULL,
        timestamp INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE exchange_info (
        id TEXT PRIMARY KEY,
        driver_name TEXT NOT NULL,
        driver_phone TEXT,
        license_plate TEXT,
        insurance_company TEXT,
        insurance_policy TEXT,
        timestamp INTEGER
      )
    ''');
  }

  // ─── Emergency Services Operations ───────────────────────

  /// Insert or replace multiple emergency services (used for seeding/syncing)
  Future<void> insertServices(List<Map<String, dynamic>> services) async {
    final db = await database;
    final batch = db.batch();

    for (var service in services) {
      batch.insert(
        'emergency_services',
        service,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Search emergency services near coordinates using bounding box first
  Future<List<Map<String, dynamic>>> getNearbyServices({
    required double latitude,
    required double longitude,
    required String category,
    required double radiusInKm,
    String? searchQuery,
  }) async {
    final db = await database;

    // Approximate bounding box calculation
    // 1 degree latitude ~ 111km
    // 1 degree longitude ~ 111km * cos(latitude)
    final double latDelta = radiusInKm / 111.0;
    final double lonDelta = radiusInKm / (111.0 * cos(latitude * pi / 180.0));

    final double minLat = latitude - latDelta;
    final double maxLat = latitude + latDelta;
    final double minLon = longitude - lonDelta;
    final double maxLon = longitude + lonDelta;

    String query = '''
      SELECT * FROM emergency_services 
      WHERE latitude >= ? AND latitude <= ? 
      AND longitude >= ? AND longitude <= ?
    ''';
    List<dynamic> arguments = [minLat, maxLat, minLon, maxLon];

    if (category.toLowerCase() != 'all') {
      query += ' AND type = ?';
      arguments.add(category.toLowerCase());
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      query += ' AND name LIKE ?';
      arguments.add('%$searchQuery%');
    }

    final List<Map<String, dynamic>> results = await db.rawQuery(query, arguments);
    return results;
  }

  // ─── Bookmarks Operations ───────────────────────────────

  Future<void> addBookmark(String serviceId) async {
    final db = await database;
    await db.insert(
      'bookmarks',
      {
        'service_id': serviceId,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeBookmark(String serviceId) async {
    final db = await database;
    await db.delete(
      'bookmarks',
      where: 'service_id = ?',
      whereArgs: [serviceId],
    );
  }

  Future<List<String>> getBookmarkedIds() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('bookmarks');
    return maps.map((map) => map['service_id'] as String).toList();
  }

  Future<List<Map<String, dynamic>>> getBookmarkedServices() async {
    final db = await database;
    final ids = await getBookmarkedIds();
    if (ids.isEmpty) return [];

    final placeholders = List.filled(ids.length, '?').join(',');
    return await db.rawQuery(
      'SELECT * FROM emergency_services WHERE id IN ($placeholders)',
      ids,
    );
  }

  // ─── SOS Alert Sync Queue ────────────────────────────────

  Future<void> queueSosAlert(Map<String, dynamic> alert) async {
    final db = await database;
    await db.insert(
      'sos_queue',
      alert,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getUnsyncedSosAlerts() async {
    final db = await database;
    return await db.query(
      'sos_queue',
      where: 'synced = 0',
    );
  }

  Future<void> markSosAlertSynced(String alertId) async {
    final db = await database;
    await db.update(
      'sos_queue',
      {'synced': 1, 'status': 'synced'},
      where: 'id = ?',
      whereArgs: [alertId],
    );
  }

  /// Delete old data from cache
  Future<void> clearAllServices() async {
    final db = await database;
    await db.delete('emergency_services');
  }

  // ─── Accident Documentation (V2) ─────────────────────────

  Future<void> saveAccidentPhoto(Map<String, dynamic> photoData) async {
    final db = await database;
    await db.insert(
      'accident_photos',
      photoData,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getAccidentPhotos() async {
    final db = await database;
    return await db.query('accident_photos', orderBy: 'timestamp DESC');
  }

  Future<void> deleteAccidentPhoto(String id) async {
    final db = await database;
    await db.delete('accident_photos', where: 'id = ?', whereArgs: [id]);
  }

  // ─── Exchange Info (V2) ──────────────────────────────────

  Future<void> saveExchangeInfo(Map<String, dynamic> info) async {
    final db = await database;
    await db.insert(
      'exchange_info',
      info,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getExchangeInfo() async {
    final db = await database;
    return await db.query('exchange_info', orderBy: 'timestamp DESC');
  }

  Future<void> deleteExchangeInfo(String id) async {
    final db = await database;
    await db.delete('exchange_info', where: 'id = ?', whereArgs: [id]);
  }
}
