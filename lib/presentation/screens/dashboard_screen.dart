import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/skeleton_loader.dart';
import '../providers/auth_provider.dart';
import '../providers/parking_provider.dart';
import '../providers/vehicle_provider.dart';
import '../../data/models/parking_session.dart';
import '../../core/utils/date_time_utils.dart';
import 'vehicle_selection_screen.dart';
import 'my_vehicles_screen.dart';
import 'profile_screen.dart';
import 'guest_parking_screen.dart';
import 'parking_history_screen.dart';

/// Main dashboard screen
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final parkingProvider = context.read<ParkingProvider>();
    final vehicleProvider = context.read<VehicleProvider>();
    
    await Future.wait([
      parkingProvider.loadActiveSessions(),
      vehicleProvider.loadVehicles(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final parkingProvider = context.watch<ParkingProvider>();
    final vehicleProvider = context.watch<VehicleProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadData,
            color: AppColors.primaryCyberBlue,
            child: CustomScrollView(
              slivers: [
                // App Bar
                SliverAppBar(
                  floating: true,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  title: Text(
                    AppConstants.appName,
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: AppColors.primaryCyberBlue,
                    ),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined),
                      onPressed: () {
                        // TODO: Navigate to notifications
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.person_outlined),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                // Content
                SliverToList(
                  delegate: SliverChildListDelegate([
                    Padding(
                      padding: const EdgeInsets.all(AppConstants.spacingL),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Welcome Message
                          _buildWelcomeSection(authProvider),
                          const SizedBox(height: AppConstants.spacingXL),

                          // Active Sessions
                          if (parkingProvider.isLoading)
                            _buildLoadingState()
                          else if (parkingProvider.hasActiveSessions)
                            _buildActiveSessionsSection(parkingProvider)
                          else
                            _buildNoActiveSessionsSection(),

                          const SizedBox(height: AppConstants.spacingXL),

                          // Quick Actions
                          _buildQuickActionsSection(vehicleProvider),
                        ],
                      ),
                    ),
                  ]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(AuthProvider authProvider) {
    final userName = authProvider.currentUser?.name ?? 'User';
    final greeting = _getGreeting();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$greeting,',
          style: AppTextStyles.bodyLarge,
        )
            .animate()
            .fadeIn()
            .slideX(begin: -0.2, end: 0),
        const SizedBox(height: AppConstants.spacingS),
        Text(
          userName,
          style: AppTextStyles.displaySmall,
        )
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 100))
            .slideX(begin: -0.2, end: 0),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Column(
      children: List.generate(
        2,
        (index) => Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.spacingL),
          child: const CardSkeleton(),
        ),
      ),
    );
  }

  Widget _buildActiveSessionsSection(ParkingProvider parkingProvider) {
    final sessions = parkingProvider.activeSessions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Active Parking',
              style: AppTextStyles.headlineSmall,
            ),
            Text(
              '${sessions.length} ${sessions.length == 1 ? 'vehicle' : 'vehicles'}',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primaryCyberBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingL),

        // Car Carousel
        if (sessions.length == 1)
          _buildSessionCard(sessions.first)
        else
          _buildSessionCarousel(sessions),
      ],
    );
  }

  Widget _buildSessionCarousel(List<ParkingSession> sessions) {
    return Column(
      children: [
        SizedBox(
          height: 400,
          child: PageView.builder(
            controller: _pageController,
            itemCount: sessions.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingS,
                ),
                child: _buildSessionCard(sessions[index]),
              );
            },
          ),
        ),
        const SizedBox(height: AppConstants.spacingM),

        // Page Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            sessions.length,
            (index) => AnimatedContainer(
              duration: AppConstants.shortAnimation,
              margin: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingXS,
              ),
              width: _currentPage == index ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? AppColors.primaryCyberBlue
                    : AppColors.borderLight,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSessionCard(ParkingSession session) {
    final duration = session.elapsedTime;
    final statusInfo = _getSessionStatusInfo(session);

    return GlassCard(
      onTap: () {
        // TODO: Navigate to session details
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Vehicle Icon
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [statusInfo['color'], statusInfo['color'].withOpacity(0.5)],
              ),
              boxShadow: [
                BoxShadow(
                  color: statusInfo['color'].withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Icon(
              Icons.directions_car_rounded,
              size: 60,
              color: AppColors.textPrimary,
            ),
          )
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(duration: const Duration(seconds: 2)),
          const SizedBox(height: AppConstants.spacingL),

          // Vehicle Info
          Text(
            session.vehicle.displayName,
            style: AppTextStyles.headlineSmall,
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            session.vehicle.licensePlate,
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: AppConstants.spacingL),

          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingL,
              vertical: AppConstants.spacingS,
            ),
            decoration: BoxDecoration(
              color: statusInfo['color'].withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppConstants.radiusCircle),
              border: Border.all(
                color: statusInfo['color'],
                width: 2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  statusInfo['icon'],
                  color: statusInfo['color'],
                  size: AppConstants.iconS,
                ),
                const SizedBox(width: AppConstants.spacingS),
                Text(
                  statusInfo['text'],
                  style: AppTextStyles.labelLarge.copyWith(
                    color: statusInfo['color'],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),

          // Slot & Duration
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildInfoItem(
                icon: Icons.local_parking_rounded,
                label: 'Slot',
                value: session.slotNumber,
              ),
              Container(
                width: 1,
                height: 40,
                color: AppColors.borderLight,
              ),
              _buildInfoItem(
                icon: Icons.access_time_rounded,
                label: 'Duration',
                value: DateTimeUtils.getDurationString(duration),
              ),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fadeIn()
        .scale();
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primaryCyberBlue),
        const SizedBox(height: AppConstants.spacingS),
        Text(label, style: AppTextStyles.labelSmall),
        const SizedBox(height: AppConstants.spacingXS),
        Text(
          value,
          style: AppTextStyles.titleMedium.copyWith(
            color: AppColors.primaryCyberBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildNoActiveSessionsSection() {
    return EmptyState(
      icon: Icons.local_parking_rounded,
      title: 'No Active Parking',
      message: 'You don\'t have any vehicles parked.\nTap below to park your car.',
      actionText: 'PARK NOW',
      onAction: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const VehicleSelectionScreen(),
          ),
        );
      },
    )
        .animate()
        .fadeIn();
  }

  Widget _buildQuickActionsSection(VehicleProvider vehicleProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: AppTextStyles.headlineSmall,
        ),
        const SizedBox(height: AppConstants.spacingL),

        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: AppConstants.spacingM,
          crossAxisSpacing: AppConstants.spacingM,
          childAspectRatio: 1.1,
          children: [
            _buildQuickActionCard(
              icon: Icons.local_parking_rounded,
              title: 'Park Car',
              subtitle: 'Start parking',
              gradient: AppColors.primaryGradient,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const VehicleSelectionScreen(),
                  ),
                );
              },
            ),
            _buildQuickActionCard(
              icon: Icons.directions_car_rounded,
              title: 'My Vehicles',
              subtitle: '${vehicleProvider.vehicles.length} vehicles',
              gradient: AppColors.secondaryGradient,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MyVehiclesScreen(),
                  ),
                );
              },
            ),
            _buildQuickActionCard(
              icon: Icons.person_add_rounded,
              title: 'Guest Parking',
              subtitle: 'Quick drops',
              gradient: AppColors.successGradient,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const GuestParkingScreen(),
                  ),
                );
              },
            ),
            _buildQuickActionCard(
              icon: Icons.history_rounded,
              title: 'History',
              subtitle: 'Past sessions',
              gradient: const LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ParkingHistoryScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    )
        .animate()
        .fadeIn(delay: const Duration(milliseconds: 300));
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient.scale(0.3),
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          border: Border.all(
            color: AppColors.borderLight,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingM),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: gradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.glowCyber,
                    blurRadius: 20,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Icon(
                icon,
                size: AppConstants.iconL,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppConstants.spacingM),
            Text(
              title,
              style: AppTextStyles.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.spacingXS),
            Text(
              subtitle,
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _getSessionStatusInfo(ParkingSession session) {
    switch (session.retrievalStatus) {
      case RetrievalStatus.requested:
        return {
          'text': 'Retrieval Requested',
          'color': AppColors.warning,
          'icon': Icons.pending_actions_rounded,
        };
      case RetrievalStatus.inProgress:
        return {
          'text': 'Coming to You',
          'color': AppColors.info,
          'icon': Icons.directions_car_rounded,
        };
      case RetrievalStatus.ready:
        return {
          'text': 'Ready for Pickup',
          'color': AppColors.success,
          'icon': Icons.check_circle_rounded,
        };
      default:
        return {
          'text': 'Securely Parked',
          'color': AppColors.success,
          'icon': Icons.verified_user_rounded,
        };
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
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
