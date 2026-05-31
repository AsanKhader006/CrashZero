import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/services/call_service.dart';
import '../../core/database/hive_boxes.dart';
import '../../core/constants/emergency_numbers.dart';
import 'providers/sos_provider.dart';

class SosActiveScreen extends ConsumerWidget {
  const SosActiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sosState = ref.watch(sosProvider);

    // If canceled, return to home
    if (sosState.status == SosStatus.idle) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/home');
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 24),
              
              // Pulsating Alert Banner
              Pulse(
                infinite: true,
                duration: const Duration(seconds: 2),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: AppColors.primary, width: 2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline_rounded, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text(
                        'SOS BROADCAST ACTIVE',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Distress Location Display
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.my_location_rounded, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Emergency Broadcast Location',
                            style: AppTextStyles.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        sosState.currentAlert?.address ?? 'Acquiring GPS Address...',
                        style: AppTextStyles.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Coordinates: ${sosState.currentAlert?.latitude.toStringAsFixed(5) ?? '0.00'}, ${sosState.currentAlert?.longitude.toStringAsFixed(5) ?? '0.00'}',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // AI Emergency Guidance
              Card(
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.smart_toy_rounded, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(
                            'AI Assistant Guidance',
                            style: AppTextStyles.titleMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        sosState.aiGuidance.isEmpty 
                            ? 'Initializing AI Assistant...' 
                            : sosState.aiGuidance,
                        style: AppTextStyles.bodyMedium.copyWith(height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Notified Responders Checklist
              Expanded(
                child: Card(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        'Notified Emergency Contacts',
                        style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Divider(),
                      const SizedBox(height: 8),
                      if (sosState.currentAlert?.contactsNotified.isEmpty ?? true)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Text(
                            'No contacts saved. Sending universal broadcasts...',
                            style: AppTextStyles.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        )
                      else
                        ...sosState.currentAlert!.contactsNotified.map((name) {
                          return ListTile(
                            leading: const Icon(Icons.check_circle_outline_rounded, color: AppColors.success),
                            title: Text(name, style: AppTextStyles.titleMedium),
                            subtitle: const Text('SMS broadcast successfully sent'),
                          );
                        }),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Universal Call Action
              Consumer(
                builder: (context, ref, child) {
                  final countryCode = HiveBoxes.settingsBox.get('country', defaultValue: 'IN') as String;
                  final universalNumber = EmergencyNumbers.getEmergencyNumber(countryCode);
                  
                  return ElevatedButton.icon(
                    onPressed: () {
                      CallService.instance.makePhoneCall(universalNumber);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      minimumSize: const Size(double.infinity, 60),
                    ),
                    icon: const Icon(Icons.phone_in_talk_rounded, color: Colors.white),
                    label: Text(
                      'CALL EMERGENCY SERVICES ($universalNumber)',
                      style: AppTextStyles.labelLarge.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),

              // End emergency SOS
              OutlinedButton(
                onPressed: () {
                  _showEndSosDialog(context, ref);
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('END SOS BROADCAST'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showEndSosDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('End Emergency SOS?'),
          content: const Text(
            'Confirming this will terminate the live broadcast and safety tracking updates.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () {
                ref.read(sosProvider.notifier).endSosAlert();
                Navigator.pop(context);
              },
              child: const Text('YES, I AM SAFE'),
            ),
          ],
        );
      },
    );
  }
}
