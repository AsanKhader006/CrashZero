import '../../features/search/models/emergency_service.dart';
import '../datasources/local_datasource.dart';
import '../../core/services/location_service.dart';

class ServiceRepository {
  final LocalDatasource _localDatasource = LocalDatasource();
  final LocationService _locationService = LocationService.instance;

  /// Fetch nearby services, calculating exact distance for accurate sorting
  Future<List<EmergencyServiceWithDistance>> getNearbyServices({
    required double latitude,
    required double longitude,
    required String category,
    required double radiusInKm,
    String? searchQuery,
  }) async {
    // Make sure DB has been seeded, otherwise seed it
    if (!_localDatasource.isDbSeeded()) {
      await _localDatasource.seedDatabaseFromAssets();
    }

    final services = await _localDatasource.getNearbyServices(
      latitude: latitude,
      longitude: longitude,
      category: category,
      radiusInKm: radiusInKm,
      searchQuery: searchQuery,
    );

    // Map and calculate exact Haversine distance
    final List<EmergencyServiceWithDistance> results = services.map((service) {
      final double distance = _locationService.getDistanceBetween(
        latitude,
        longitude,
        service.latitude,
        service.longitude,
      );
      return EmergencyServiceWithDistance(
        service: service,
        distanceInKm: distance,
      );
    }).toList();

    // Sort closest first
    results.sort((a, b) => a.distanceInKm.compareTo(b.distanceInKm));

    // Filter results strictly within radiusInKm
    return results.where((item) => item.distanceInKm <= radiusInKm).toList();
  }

  // Bookmarks
  Future<void> toggleBookmark(String serviceId) async {
    final bookmarked = await _localDatasource.getBookmarkedServiceIds();
    if (bookmarked.contains(serviceId)) {
      await _localDatasource.removeBookmark(serviceId);
    } else {
      await _localDatasource.saveBookmark(serviceId);
    }
  }

  Future<bool> isBookmarked(String serviceId) async {
    final bookmarked = await _localDatasource.getBookmarkedServiceIds();
    return bookmarked.contains(serviceId);
  }

  Future<List<EmergencyServiceWithDistance>> getBookmarkedServices(
    double currentLat,
    double currentLng,
  ) async {
    final services = await _localDatasource.getBookmarkedServices();
    return services.map((service) {
      final double distance = _locationService.getDistanceBetween(
        currentLat,
        currentLng,
        service.latitude,
        service.longitude,
      );
      return EmergencyServiceWithDistance(
        service: service,
        distanceInKm: distance,
      );
    }).toList();
  }
}

class EmergencyServiceWithDistance {
  final EmergencyService service;
  final double distanceInKm;

  EmergencyServiceWithDistance({
    required this.service,
    required this.distanceInKm,
  });
}
