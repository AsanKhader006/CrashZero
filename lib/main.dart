import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';
import 'core/database/hive_boxes.dart';
import 'core/database/local_database.dart';
import 'core/database/sync_manager.dart';
import 'data/datasources/local_datasource.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive caching layers
  await HiveBoxes.init();

  // Initialize SQLite databases
  await LocalDatabase.instance.database;

  // Seed SQLite with mock regional services if not already seeded
  final localDatasource = LocalDatasource();
  if (!localDatasource.isDbSeeded()) {
    await localDatasource.seedDatabaseFromAssets();
  }

  // Initialize offline tile caching engine
  await FMTCObjectBoxBackend().initialise();
  await FMTCStore('offlineMapStore').manage.create();

  // Start background monitoring for offline-to-online triggers
  SyncManager.instance.startMonitoring();

  runApp(
    const ProviderScope(
      child: RoadSosApp(),
    ),
  );
}
