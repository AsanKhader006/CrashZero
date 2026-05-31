import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/services/call_service.dart';
import '../../core/services/location_service.dart';
import 'providers/search_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  final String category;
  final double lat;
  final double lng;

  const SearchScreen({
    super.key,
    required this.category,
    required this.lat,
    required this.lng,
  });

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  final List<double> _radii = [1.0, 5.0, 10.0, 25.0];
  double _selectedRadius = 10.0;
  String _selectedCategory = 'all';

  final List<String> _categories = ['all', 'hospital', 'ambulance', 'police', 'towing', 'puncture', 'showroom'];
  
  StreamSubscription<Position>? _locationSub;
  late double _currentLat;
  late double _currentLng;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.category;
    _currentLat = widget.lat;
    _currentLng = widget.lng;

    LocationService.instance.startLocationTracking();
    _locationSub = LocationService.instance.locationStream.listen((pos) {
      if (mounted) {
        final distance = LocationService.instance.getDistanceBetween(
          _currentLat, _currentLng, pos.latitude, pos.longitude
        );
        // Refresh services if location changed by more than 100 meters
        if (distance > 0.1) {
          setState(() {
            _currentLat = pos.latitude;
            _currentLng = pos.longitude;
          });
          _triggerSearch();
        }
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _triggerSearch();
    });
  }

  void _triggerSearch() {
    ref.read(searchProvider.notifier).searchServices(
      latitude: _currentLat,
      longitude: _currentLng,
      category: _selectedCategory,
      radius: _selectedRadius,
      query: _searchController.text,
    );
  }

  @override
  void dispose() {
    _locationSub?.cancel();
    LocationService.instance.stopLocationTracking();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Emergency Services Locator'),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined),
            onPressed: () {
              context.push(
                '/map-view?lat=$_currentLat&lng=$_currentLng&category=$_selectedCategory&radius=$_selectedRadius',
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextFormField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search hospitals, police stations...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            _triggerSearch();
                          },
                        )
                      : null,
                ),
                onFieldSubmitted: (_) => _triggerSearch(),
              ),
            ),

            // Category Tab Chips
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text(cat.toUpperCase()),
                      onSelected: (val) {
                        setState(() {
                          _selectedCategory = cat;
                        });
                        _triggerSearch();
                      },
                    ),
                  );
                },
              ),
            ),

            // Distance Radii Chips
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: SizedBox(
                height: 38,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _radii.length,
                  itemBuilder: (context, index) {
                    final r = _radii[index];
                    final isSelected = _selectedRadius == r;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        selected: isSelected,
                        label: Text('${r.toStringAsFixed(0)} km'),
                        onSelected: (val) {
                          if (val) {
                            setState(() {
                              _selectedRadius = r;
                            });
                            _triggerSearch();
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
            ),

            const Divider(),

            // Service Lists
            Expanded(
              child: searchState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : searchState.services.isEmpty
                      ? Center(
                          child: Text(
                            'No emergency services found in this radius.',
                            style: AppTextStyles.bodyMedium,
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: searchState.services.length,
                          itemBuilder: (context, index) {
                            final item = searchState.services[index];
                            final service = item.service;
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: InkWell(
                                onTap: () {
                                  context.push('/service-detail?id=${service.id}');
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Category Symbol
                                      Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: AppColors.getCategorySurface(service.type),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Center(
                                          child: Text(
                                            service.type == 'hospital' ? '🏥' : service.type == 'police' ? '🚔' : service.type == 'towing' ? '🚗' : '🔧',
                                            style: const TextStyle(fontSize: 20),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      
                                      // Metadata details
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              service.name,
                                              style: AppTextStyles.titleMedium,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              service.address,
                                              style: AppTextStyles.bodySmall,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                const Icon(Icons.star, color: Colors.amber, size: 14),
                                                const SizedBox(width: 2),
                                                Text(service.rating.toString(), style: AppTextStyles.bodySmall),
                                                const SizedBox(width: 8),
                                                Text(
                                                  '${item.distanceInKm.toStringAsFixed(1)} km away',
                                                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),

                                      // Call Trigger Action
                                      IconButton(
                                        icon: const Icon(Icons.phone_in_talk_rounded, color: AppColors.success),
                                        onPressed: () {
                                          CallService.instance.makePhoneCall(service.phone);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
