import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import 'providers/profile_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileProvider);
    final user = profileState.profile;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
          children: [
            // Header card
            Center(
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        user?.name.isNotEmpty ?? false ? user!.name[0].toUpperCase() : 'U',
                        style: AppTextStyles.displayMedium.copyWith(color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user?.name ?? 'RoadSoS User',
                    style: AppTextStyles.headlineLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.phone ?? 'No Phone Added',
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 24),

            // Profile Menus
            _buildMenuCard(
              context,
              'Medical Profile',
              'Blood group, allergies, conditions',
              Icons.medical_services_outlined,
              () => context.push('/medical-info'),
            ),
            const SizedBox(height: 16),
            _buildMenuCard(
              context,
              'Emergency Contacts',
              'Manage 3-10 responder contacts',
              Icons.people_outline_rounded,
              () => context.push('/emergency-contacts'),
            ),
            const SizedBox(height: 16),
            _buildMenuCard(
              context,
              'App Settings',
              'Country override, translations, system cache',
              Icons.settings_outlined,
              () => context.push('/settings'),
            ),

            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 32),

            // IIT Madras Hackathon footer credits
            Text(
              'RoadSoS v1.0.0 (Hackathon MVP)',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),

          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(icon, color: AppColors.primary, size: 28),
        title: Text(title, style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(subtitle, style: AppTextStyles.bodyMedium),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
