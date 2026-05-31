import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import 'providers/sos_provider.dart';

class SosCountdownScreen extends ConsumerWidget {
  const SosCountdownScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sosState = ref.watch(sosProvider);

    // If SOS goes active, route to active screen
    if (sosState.status == SosStatus.active) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/sos-active');
      });
    } else if (sosState.status == SosStatus.idle) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/home');
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            // Dark glowing rings background
            Center(
              child: ZoomIn(
                duration: const Duration(seconds: 1),
                child: Container(
                  width: AppDimensions.sosCountdownSize + 100,
                  height: AppDimensions.sosCountdownSize + 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.05),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),

            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'SOS BROADCAST TRIGGERING IN',
                    style: AppTextStyles.labelLarge.copyWith(
                      letterSpacing: 2,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Big countdown text
                  Pulse(
                    infinite: true,
                    duration: const Duration(seconds: 1),
                    child: Text(
                      '${sosState.countdown}',
                      style: AppTextStyles.sosCountdown.copyWith(
                        fontSize: 120,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  Text(
                    'Sending live GPS coordinates & medical info\nto emergency contacts via SMS broadcast.',
                    style: AppTextStyles.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Cancel Button
            Positioned(
              bottom: 60,
              left: 40,
              right: 40,
              child: FadeInUp(
                duration: const Duration(milliseconds: 500),
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(sosProvider.notifier).cancelSosCountdown();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white, width: 2),
                    minimumSize: const Size(double.infinity, 56),
                  ),
                  child: Text(
                    'TAP TO CANCEL',
                    style: AppTextStyles.labelLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
