import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/connectivity_service.dart';

class HomeState {
  final Position? position;
  final String address;
  final bool isOnline;
  final bool isLoading;

  HomeState({
    this.position,
    this.address = 'Locating...',
    this.isOnline = true,
    this.isLoading = false,
  });

  HomeState copyWith({
    Position? position,
    String? address,
    bool? isOnline,
    bool? isLoading,
  }) {
    return HomeState(
      position: position ?? this.position,
      address: address ?? this.address,
      isOnline: isOnline ?? this.isOnline,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  HomeNotifier() : super(HomeState()) {
    _init();
  }

  final _locationService = LocationService.instance;
  final _connectivityService = ConnectivityService.instance;

  void _init() async {
    state = state.copyWith(isLoading: true);
    
    // Check initial online status
    final online = await _connectivityService.isOnline();
    state = state.copyWith(isOnline: online);

    // Stream connectivity changes
    _connectivityService.connectionStream.listen((isOnline) {
      state = state.copyWith(isOnline: isOnline);
    });

    // Load current position
    await refreshLocation();
  }

  Future<void> refreshLocation() async {
    state = state.copyWith(isLoading: true);
    final pos = await _locationService.getCurrentLocation();
    if (pos != null) {
      final addr = await _locationService.getAddressFromLatLng(pos.latitude, pos.longitude);
      state = state.copyWith(
        position: pos,
        address: addr,
        isLoading: false,
      );
    } else {
      state = state.copyWith(
        address: 'Failed to locate. Tap to retry.',
        isLoading: false,
      );
    }
  }
}

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier();
});
