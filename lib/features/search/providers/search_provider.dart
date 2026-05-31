import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/service_repository.dart';

class SearchState {
  final List<EmergencyServiceWithDistance> services;
  final String category;
  final double radius;
  final String searchQuery;
  final bool isLoading;
  final String errorMessage;

  SearchState({
    this.services = const [],
    this.category = 'all',
    this.radius = 10.0,
    this.searchQuery = '',
    this.isLoading = false,
    this.errorMessage = '',
  });

  SearchState copyWith({
    List<EmergencyServiceWithDistance>? services,
    String? category,
    double? radius,
    String? searchQuery,
    bool? isLoading,
    String? errorMessage,
  }) {
    return SearchState(
      services: services ?? this.services,
      category: category ?? this.category,
      radius: radius ?? this.radius,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class SearchNotifier extends StateNotifier<SearchState> {
  SearchNotifier() : super(SearchState());

  final _serviceRepository = ServiceRepository();

  Future<void> searchServices({
    required double latitude,
    required double longitude,
    String? category,
    double? radius,
    String? query,
  }) async {
    state = state.copyWith(
      isLoading: true,
      category: category ?? state.category,
      radius: radius ?? state.radius,
      searchQuery: query ?? state.searchQuery,
    );

    try {
      final results = await _serviceRepository.getNearbyServices(
        latitude: latitude,
        longitude: longitude,
        category: state.category,
        radiusInKm: state.radius,
        searchQuery: state.searchQuery,
      );

      state = state.copyWith(
        services: results,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        services: [],
        isLoading: false,
        errorMessage: 'Failed to search emergency services.',
      );
    }
  }
}

final searchProvider = StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  return SearchNotifier();
});
