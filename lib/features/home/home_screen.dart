import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/pulse_button.dart';
import '../../core/widgets/emergency_card.dart';
import '../../core/widgets/offline_banner.dart';
import 'providers/home_provider.dart';
import '../../features/sos/providers/sos_provider.dart';
import '../../features/profile/providers/profile_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _onCategoryTap(BuildContext context, String category, HomeState homeState) {
    final lat = homeState.position?.latitude ?? 12.9915; // default to IIT Madras
    final lng = homeState.position?.longitude ?? 80.2336;
    context.push('/search?category=$category&lat=$lat&lng=$lng');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);
    final sosState = ref.watch(sosProvider);
    final profileState = ref.watch(profileProvider);

    // If SOS active, route or overlay the SOS screen immediately
    if (sosState.status == SosStatus.countingDown) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/sos-countdown');
      });
    } else if (sosState.status == SosStatus.active) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/sos-active');
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Offline banner
            OfflineBanner(isOffline: !homeState.isOnline),
            
            // Location Header
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.screenPaddingH,
                vertical: 12,
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Location',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          homeState.address,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.my_location_rounded, color: AppColors.textSecondary),
                    onPressed: () {
                      ref.read(homeProvider.notifier).refreshLocation();
                    },
                  ),
                ],
              ),
            ),

            const Divider(),

            // Main Content Area
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.screenPaddingH,
                  vertical: 16,
                ),
                children: [
                  // Center SOS Area
                  const SizedBox(height: 12),
                  Center(
                    child: Column(
                      children: [
                        Text(
                          'EMERGENCY ASSISTANCE',
                          style: AppTextStyles.labelMedium.copyWith(
                            letterSpacing: 2,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap for instant dispatch and broadcast alerts',
                          style: AppTextStyles.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        PulseButton(
                          onPressed: () {
                            ref.read(sosProvider.notifier).startSosCountdown();
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Quick Actions Grid (2x2)
                  Text(
                    'Quick Response Services',
                    style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1, // Reduced to give more vertical space and prevent overflow
                    children: [
                      EmergencyCard(
                        label: 'Ambulance',
                        subtitle: 'Trauma & Medical',
                        icon: Icons.airport_shuttle_rounded,
                        accentColor: AppColors.ambulance,
                        onTap: () => _onCategoryTap(context, 'ambulance', homeState),
                      ),
                      EmergencyCard(
                        label: 'Police',
                        subtitle: 'Safety & Traffic',
                        icon: Icons.local_police_rounded,
                        accentColor: AppColors.police,
                        onTap: () => _onCategoryTap(context, 'police', homeState),
                      ),
                      EmergencyCard(
                        label: 'Hospital',
                        subtitle: 'Emergency Rooms',
                        icon: Icons.local_hospital_rounded,
                        accentColor: AppColors.hospital,
                        onTap: () => _onCategoryTap(context, 'hospital', homeState),
                      ),
                      EmergencyCard(
                        label: 'Towing Service',
                        subtitle: 'Accident Recovery',
                        icon: Icons.car_repair_rounded,
                        accentColor: AppColors.towing,
                        onTap: () => _onCategoryTap(context, 'towing', homeState),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Bookmarks Section
                  if (profileState.bookmarkedServices.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Bookmarked Services',
                          style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () {
                            final lat = homeState.position?.latitude ?? 12.9915;
                            final lng = homeState.position?.longitude ?? 80.2336;
                            context.push('/search?category=all&lat=$lat&lng=$lng');
                          },
                          child: const Text('View All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: profileState.bookmarkedServices.length,
                        itemBuilder: (context, index) {
                          final item = profileState.bookmarkedServices[index];
                          return Container(
                            width: 200,
                            margin: const EdgeInsets.only(right: 12),
                            child: Card(
                              child: ListTile(
                                title: Text(
                                  item.service.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.titleMedium.copyWith(fontSize: 13),
                                ),
                                subtitle: Text(
                                  '${item.distanceInKm.toStringAsFixed(1)} km away',
                                  style: AppTextStyles.bodySmall,
                                ),
                                trailing: const Icon(Icons.chevron_right_rounded),
                                onTap: () {
                                  context.push('/service-detail?id=${item.service.id}');
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push('/chatbot');
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.support_agent_rounded, color: Colors.white),
        label: const Text('Emergency AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
