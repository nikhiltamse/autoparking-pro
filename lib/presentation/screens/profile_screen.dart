import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/glass_card.dart';
import '../providers/auth_provider.dart';
import 'auth/welcome_screen.dart';

/// Profile screen
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // App Bar
                Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingL),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      const SizedBox(width: AppConstants.spacingM),
                      Text(
                        'Profile',
                        style: AppTextStyles.headlineMedium,
                      ),
                    ],
                  ),
                ),

                // Profile Header
                Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingL),
                  child: GlassCard(
                    child: Column(
                      children: [
                        // Avatar
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.primaryGradient,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.glowCyber,
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: user?.photoUrl != null
                              ? ClipOval(
                                  child: Image.network(
                                    user!.photoUrl!,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Icon(
                                  Icons.person,
                                  size: 50,
                                  color: AppColors.textPrimary,
                                ),
                        )
                            .animate()
                            .scale(duration: AppConstants.mediumAnimation),
                        const SizedBox(height: AppConstants.spacingL),

                        // Name
                        Text(
                          user?.name ?? 'User',
                          style: AppTextStyles.headlineSmall,
                        ),
                        const SizedBox(height: AppConstants.spacingS),

                        // Email
                        Text(
                          user?.email ?? '',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primaryCyberBlue,
                          ),
                        ),
                        if (user?.phone != null) ...[
                          const SizedBox(height: AppConstants.spacingS),
                          Text(
                            user!.phone!,
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn()
                      .slideY(begin: 0.2, end: 0),
                ),

                // Settings Options
                Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingL),
                  child: Column(
                    children: [
                      _buildSettingOption(
                        context,
                        icon: Icons.person_outline,
                        title: 'Edit Profile',
                        onTap: () {
                          // TODO: Navigate to edit profile
                        },
                      ),
                      const SizedBox(height: AppConstants.spacingM),
                      
                      if (authProvider.isBiometricAvailable)
                        _buildSettingOption(
                          context,
                          icon: Icons.fingerprint,
                          title: 'Biometric Login',
                          trailing: Switch(
                            value: authProvider.isBiometricEnabled,
                            onChanged: (value) async {
                              if (value) {
                                await authProvider.enableBiometric();
                              } else {
                                await authProvider.disableBiometric();
                              }
                            },
                            activeColor: AppColors.primaryCyberBlue,
                          ),
                        ),
                      const SizedBox(height: AppConstants.spacingM),

                      _buildSettingOption(
                        context,
                        icon: Icons.notifications_outline,
                        title: 'Notifications',
                        onTap: () {
                          // TODO: Navigate to notifications settings
                        },
                      ),
                      const SizedBox(height: AppConstants.spacingM),

                      _buildSettingOption(
                        context,
                        icon: Icons.security_outlined,
                        title: 'Privacy & Security',
                        onTap: () {
                          // TODO: Navigate to privacy settings
                        },
                      ),
                      const SizedBox(height: AppConstants.spacingM),

                      _buildSettingOption(
                        context,
                        icon: Icons.help_outline,
                        title: 'Help & Support',
                        onTap: () {
                          // TODO: Navigate to help
                        },
                      ),
                      const SizedBox(height: AppConstants.spacingM),

                      _buildSettingOption(
                        context,
                        icon: Icons.info_outline,
                        title: 'About',
                        onTap: () {
                          _showAboutDialog(context);
                        },
                      ),
                      const SizedBox(height: AppConstants.spacingXL),

                      // Logout Button
                      GestureDetector(
                        onTap: () => _handleLogout(context, authProvider),
                        child: GlassCard(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(
                                  AppConstants.spacingM,
                                ),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.error.withOpacity(0.2),
                                ),
                                child: const Icon(
                                  Icons.logout,
                                  color: AppColors.error,
                                ),
                              ),
                              const SizedBox(width: AppConstants.spacingL),
                              Expanded(
                                child: Text(
                                  'Logout',
                                  style: AppTextStyles.titleMedium.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingM),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient.scale(0.3),
              ),
              child: Icon(icon, color: AppColors.primaryCyberBlue),
            ),
            const SizedBox(width: AppConstants.spacingL),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.titleMedium,
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textSecondary,
                ),
          ],
        ),
      ),
    );
  }

  void _handleLogout(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await authProvider.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('LOGOUT'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About AutoParking Pro'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Version 2.0.0',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: AppConstants.spacingM),
            Text(
              'Smart Automated Parking Management System',
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: AppConstants.spacingM),
            Text(
              '© 2026 AutoParking. All rights reserved.',
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }
}

// Extension to scale gradient opacity
extension GradientExtension on Gradient {
  Gradient scale(double opacity) {
    if (this is LinearGradient) {
      final gradient = this as LinearGradient;
      return LinearGradient(
        colors: gradient.colors.map((c) => c.withOpacity(opacity)).toList(),
        begin: gradient.begin,
        end: gradient.end,
      );
    }
    return this;
  }
}
