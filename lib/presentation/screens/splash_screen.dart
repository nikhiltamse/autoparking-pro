import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../presentation/providers/auth_provider.dart';
import 'auth/welcome_screen.dart';

/// Splash screen with animated logo
class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    // Wait for splash animation
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    // Check auth status
    final authProvider = context.read<AuthProvider>();
    await authProvider.checkAuthStatus();

    if (!mounted) return;

    // Navigate to appropriate screen
    if (authProvider.isAuthenticated) {
      // TODO: Navigate to dashboard when ready
      // Navigator.of(context).pushReplacement(
      //   MaterialPageRoute(builder: (_) => const DashboardScreen()),
      // );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated Logo
              Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.glowCyber,
                      blurRadius: 60,
                      spreadRadius: 20,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.local_parking_rounded,
                  size: 80,
                  color: AppColors.textPrimary,
                ),
              )
                  .animate()
                  .scale(
                    duration: AppConstants.longAnimation,
                    curve: Curves.elasticOut,
                  )
                  .fadeIn(
                    duration: AppConstants.mediumAnimation,
                  ),
              const SizedBox(height: AppConstants.spacingXL),
              
              // App Name
              Text(
                AppConstants.appName,
                style: AppTextStyles.displaySmall.copyWith(
                  letterSpacing: 2.0,
                ),
              )
                  .animate(delay: const Duration(milliseconds: 300))
                  .fadeIn(
                    duration: AppConstants.mediumAnimation,
                  )
                  .slideY(
                    begin: 0.2,
                    end: 0,
                    duration: AppConstants.mediumAnimation,
                  ),
              const SizedBox(height: AppConstants.spacingS),
              
              // Tagline
              Text(
                AppConstants.appTagline,
                style: AppTextStyles.bodyLarge.copyWith(
                  color: AppColors.primaryCyberBlue,
                  letterSpacing: 1.5,
                ),
              )
                  .animate(delay: const Duration(milliseconds: 500))
                  .fadeIn(
                    duration: AppConstants.mediumAnimation,
                  ),
              const SizedBox(height: AppConstants.spacingXXL),
              
              // Loading Indicator
              const SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.primaryCyberBlue,
                  ),
                ),
              )
                  .animate(delay: const Duration(milliseconds: 700))
                  .fadeIn(
                    duration: AppConstants.mediumAnimation,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
