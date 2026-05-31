import 'dart:async';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/database/hive_boxes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _showText = false;
  bool _showTagline = false;
  String _typedText = '';
  final String _targetText = 'RoadSoS';

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Sequence the animations
    Timer(const Duration(milliseconds: 10), () {
      setState(() {
        _showText = true;
      });
      _startTypewriter();
    });

    Timer(const Duration(milliseconds: 20), () {
      setState(() {
        _showTagline = true;
      });
    });

    Timer(const Duration(milliseconds: 50), _navigateToNextScreen);
  }

  void _startTypewriter() {
    int index = 0;
    Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (index < _targetText.length) {
        setState(() {
          _typedText += _targetText[index];
        });
        index++;
      } else {
        timer.cancel();
      }
    });
  }

  void _navigateToNextScreen() {
    if (!mounted) return;
    
    // Check onboarding status
    final hasOnboarded = HiveBoxes.onboardingBox.get('completed', defaultValue: false) as bool;
    final hasProfile = HiveBoxes.userBox.get('profile') != null;

    if (!hasOnboarded) {
      context.go('/onboarding');
    } else if (!hasProfile) {
      context.go('/profile-setup');
    } else {
      context.go('/home');
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background subtle ambient lights
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.08),
              ),
            ),
          ),
          
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Glowing Pulse shield emblem
                ZoomIn(
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.elasticOut,
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      return Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.surface,
                          border: Border.all(
                            color: AppColors.primary.withValues(
                              alpha: 0.2 + 0.3 * _pulseController.value,
                            ),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(
                                alpha: 0.1 + 0.15 * _pulseController.value,
                              ),
                              blurRadius: 40,
                              spreadRadius: 5 + 10 * _pulseController.value,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.security_rounded,
                          size: 80,
                          color: AppColors.primary,
                        ),
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Typewriter app name
                if (_showText)
                  Text(
                    _typedText,
                    style: AppTextStyles.displayMedium.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      shadows: [
                        Shadow(
                          color: AppColors.primary.withValues(alpha: 0.5),
                          blurRadius: 15,
                        ),
                      ],
                    ),
                  )
                else
                  const SizedBox(height: 38), // matching text height
                
                const SizedBox(height: 12),
                
                // Tagline fade-in
                if (_showTagline)
                  FadeInUp(
                    duration: const Duration(milliseconds: 800),
                    from: 20,
                    child: Text(
                      'Your Lifeline on the Road',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 1.2,
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 21),
              ],
            ),
          ),
          
          // IIT Madras Hackathon Credit
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: FadeIn(
              delay: const Duration(milliseconds: 2500),
              child: Column(
                children: [
                  Text(
                    'IIT MADRAS HACKATHON 2026',
                    style: AppTextStyles.labelSmall.copyWith(
                      letterSpacing: 2.0,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'CoERS · RBC Labs',
                    style: AppTextStyles.labelSmall.copyWith(
                      letterSpacing: 1.0,
                      color: AppColors.primary.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
