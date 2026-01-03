import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/gradient_button.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Welcome/Onboarding screen
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacingXL),
            child: Column(
              children: [
                const Spacer(),
                
                // Hero Image/Animation
                Container(
                  width: 200,
                  height: 200,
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
                    Icons.directions_car_rounded,
                    size: 100,
                    color: AppColors.textPrimary,
                  ),
                )
                    .animate()
                    .scale(
                      duration: AppConstants.longAnimation,
                      curve: Curves.elasticOut,
                    )
                    .fadeIn(),
                const SizedBox(height: AppConstants.spacingXXL),
                
                // Welcome Text
                Text(
                  'Welcome to\n${AppConstants.appName}',
                  style: AppTextStyles.displayMedium,
                  textAlign: TextAlign.center,
                )
                    .animate(delay: const Duration(milliseconds: 300))
                    .fadeIn()
                    .slideY(begin: 0.2, end: 0),
                const SizedBox(height: AppConstants.spacingM),
                
                // Description
                Text(
                  'Experience the future of automated parking.\nSmart, secure, and seamless.',
                  style: AppTextStyles.bodyLarge,
                  textAlign: TextAlign.center,
                )
                    .animate(delay: const Duration(milliseconds: 500))
                    .fadeIn(),
                const Spacer(),
                
                // Buttons
                GradientButton(
                  text: 'GET STARTED',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RegisterScreen(),
                      ),
                    );
                  },
                  width: double.infinity,
                  icon: Icons.rocket_launch,
                )
                    .animate(delay: const Duration(milliseconds: 700))
                    .fadeIn()
                    .slideY(begin: 0.2, end: 0),
                const SizedBox(height: AppConstants.spacingM),
                
                OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LoginScreen(),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 56),
                  ),
                  child: const Text('SIGN IN'),
                )
                    .animate(delay: const Duration(milliseconds: 800))
                    .fadeIn()
                    .slideY(begin: 0.2, end: 0),
                const SizedBox(height: AppConstants.spacingXL),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
