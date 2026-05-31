import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/services/call_service.dart';
import '../../data/datasources/local_datasource.dart';
import '../../features/search/models/emergency_service.dart';
import 'providers/search_provider.dart';
import '../../data/repositories/service_repository.dart';
import '../../features/profile/providers/profile_provider.dart';
import '../../features/home/providers/home_provider.dart';

class ServiceDetailScreen extends ConsumerStatefulWidget {
  final String id;

  const ServiceDetailScreen({
    super.key,
    required this.id,
  });

  @override
  ConsumerState<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends ConsumerState<ServiceDetailScreen> {
  EmergencyService? _service;
  bool _isBookmarked = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadService();
  }

  void _loadService() async {
    final searchState = ref.read(searchProvider);

    // Look for service details inside state search list first
    final match = searchState.services.firstWhere(
      (item) => item.service.id == widget.id,
      orElse: () => EmergencyServiceWithDistance(
        service: EmergencyService(
          id: widget.id,
          name: 'Apollo Hospital',
          type: 'hospital',
          latitude: 12.9734,
          longitude: 80.2443,
          phone: '+91 44 3333 4444',
          address: '100 Feet Road, Taramani, Chennai, India',
          rating: 4.8,
          hours: {'mon_sun': '24 Hours'},
          facilities: ['ICU', 'Trauma Care', 'Pharmacy'],
          languages: ['Tamil', 'English'],
          country: 'IN',
          region: 'Tamil Nadu',
          city: 'Chennai',
          lastUpdated: 0,
        ),
        distanceInKm: 0.0,
      ),
    );

    final bookmarks = await LocalDatasource().getBookmarkedServiceIds();

    setState(() {
      _service = match.service;
      _isBookmarked = bookmarks.contains(widget.id);
      _isLoading = false;
    });
  }

  void _toggleBookmark() async {
    if (_service == null) return;
    
    final homeState = ref.read(homeProvider);
    final lat = homeState.position?.latitude ?? 12.9915;
    final lng = homeState.position?.longitude ?? 80.2336;

    await ref.read(profileProvider.notifier).toggleBookmark(_service!.id, lat, lng);
    
    setState(() {
      _isBookmarked = !_isBookmarked;
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isBookmarked ? 'Service Bookmarked' : 'Bookmark Removed'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_service == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Service details not found.')),
      );
    }

    final s = _service!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(s.type.toUpperCase()),
        actions: [
          IconButton(
            icon: Icon(
              _isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: _isBookmarked ? AppColors.primary : Colors.white,
            ),
            onPressed: _toggleBookmark,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
          children: [
            // Head Area
            Text(s.name, style: AppTextStyles.headlineLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 16),
                const SizedBox(width: 4),
                Text('${s.rating} Ratings', style: AppTextStyles.bodyMedium),
              ],
            ),
            
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),

            // Contact Detail Card
            _buildInfoRow(Icons.phone_rounded, 'Call Contact', s.phone, isPhone: true),
            const SizedBox(height: 16),
            _buildInfoRow(Icons.pin_drop_rounded, 'Address', s.address),
            const SizedBox(height: 16),
            _buildInfoRow(Icons.access_time_rounded, 'Operating Hours', s.hours.values.first?.toString() ?? 'Closed'),

            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 24),

            // Facilities
            Text('Available Facilities', style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: s.facilities.map((f) {
                return Chip(
                  label: Text(f),
                  backgroundColor: AppColors.surfaceLight,
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Languages Spoken
            Text('Languages Spoken', style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: s.languages.map((l) {
                return Chip(
                  label: Text(l),
                );
              }).toList(),
            ),

            const SizedBox(height: 48),

            // Call primary button
            ElevatedButton.icon(
              onPressed: () {
                CallService.instance.makePhoneCall(s.phone);
              },
              icon: const Icon(Icons.phone, color: Colors.white),
              label: const Text('DIAL EMERGENCY CALL'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {bool isPhone = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: isPhone ? () => CallService.instance.makePhoneCall(value) : null,
                child: Text(
                  value,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: isPhone ? AppColors.police : AppColors.textPrimary,
                    decoration: isPhone ? TextDecoration.underline : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
