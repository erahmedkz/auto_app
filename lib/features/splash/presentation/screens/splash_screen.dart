import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/shared_preferences_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.elasticOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _logoController.forward();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    // Ждём минимум 2.5 секунды для красивой анимации
    await Future.delayed(const Duration(milliseconds: 2500));

    if (!mounted) return;

    // Ждём пока authState загрузится (не loading)
    int attempts = 0;
    const maxAttempts = 10;

    while (attempts < maxAttempts) {
      final authState = ref.read(authStateProvider);
      if (!authState.isLoading) break;

      await Future.delayed(const Duration(milliseconds: 300));
      attempts++;
    }

    if (!mounted) return;

    final isFirstLaunch = ref.read(firstLaunchProvider);
    final currentAuthState = ref.read(authStateProvider);

    if (isFirstLaunch) {
      context.go(AppRoutes.onboarding);
    } else if (currentAuthState.hasValue && currentAuthState.value != null) {
      context.go(AppRoutes.home);
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.deepBlack,
              AppColors.deepBlackLight,
              AppColors.charcoal,
            ],
          ),
        ),
        child: Stack(
          children: [
            // Decorative Gradient Circles
            Positioned(
              top: -150,
              right: -100,
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.electricBlue.withValues(alpha: 0.15),
                      Colors.transparent,
                    ],
                  ),
                ),
              ).animate()
                .fadeIn(duration: const Duration(seconds: 1))
                .scale(begin: const Offset(0.5, 0.5), end: const Offset(1, 1)),
            ),
            Positioned(
              bottom: -100,
              left: -80,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.neonCyan.withValues(alpha: 0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              ).animate()
                .fadeIn(duration: const Duration(seconds: 1), delay: const Duration(milliseconds: 300))
                .scale(begin: const Offset(0.5, 0.5), end: const Offset(1, 1)),
            ),

            // Main Content
            SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Animated Logo with Glow
                    AnimatedBuilder(
                      animation: Listenable.merge([_logoController, _pulseController]),
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _scaleAnimation.value * _pulseAnimation.value,
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppColors.electricGradient,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.electricBlue.withValues(alpha: 0.5),
                                  blurRadius: 40,
                                  spreadRadius: 10,
                                ),
                                BoxShadow(
                                  color: AppColors.neonCyan.withValues(alpha: 0.3),
                                  blurRadius: 60,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.directions_car_rounded,
                              size: 80,
                              color: AppColors.deepBlack,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 50),

                    // App Name with Gradient
                    ShaderMask(
                      shaderCallback: (bounds) =>
                          AppColors.electricGradient.createShader(bounds),
                      child: Text(
                        'AUTO',
                        style: GoogleFonts.inter(
                          fontSize: 56,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 12,
                        ),
                      ),
                    ).animate()
                      .fadeIn(duration: const Duration(milliseconds: 800), delay: const Duration(milliseconds: 400))
                      .slideY(begin: 0.3, end: 0),

                    Text(
                      'MARKETPLACE',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w300,
                        color: AppColors.textSecondaryDark,
                        letterSpacing: 8,
                      ),
                    ).animate()
                      .fadeIn(duration: const Duration(milliseconds: 800), delay: const Duration(milliseconds: 600))
                      .slideY(begin: 0.3, end: 0),

                    const SizedBox(height: 100),

                    // Loading Indicator
                    SizedBox(
                      width: 50,
                      height: 50,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.electricBlue,
                        ),
                      ),
                    ).animate()
                      .fadeIn(duration: const Duration(milliseconds: 600), delay: const Duration(milliseconds: 1000)),

                    const SizedBox(height: 24),

                    // Loading Text
                    Text(
                      'Подготовка...',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.textSecondaryDark,
                        letterSpacing: 1,
                      ),
                    ).animate()
                      .fadeIn(duration: const Duration(milliseconds: 600), delay: const Duration(milliseconds: 1200)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
