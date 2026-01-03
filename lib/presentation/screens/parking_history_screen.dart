import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/empty_state.dart';
import '../providers/parking_provider.dart';
import '../../data/models/parking_session.dart';
import '../../core/utils/date_time_utils.dart';

/// Parking history screen
class ParkingHistoryScreen extends StatefulWidget {
  const ParkingHistoryScreen({Key? key}) : super(key: key);

  @override
  State<ParkingHistoryScreen> createState() => _ParkingHistoryScreenState();
}

class _ParkingHistoryScreenState extends State<ParkingHistoryScreen> {
  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    await context.read<ParkingProvider>().loadParkingHistory();
  }

  @override
  Widget build(BuildContext context) {
    final parkingProvider = context.watch<ParkingProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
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
                      'Parking History',
                      style: AppTextStyles.headlineMedium,
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: parkingProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : parkingProvider.pastSessions.isEmpty
                        ? _buildEmptyState()
                        : _buildHistoryList(parkingProvider),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryList(ParkingProvider parkingProvider) {
    return RefreshIndicator(
      onRefresh: _loadHistory,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        itemCount: parkingProvider.pastSessions.length,
        itemBuilder: (context, index) {
          final session = parkingProvider.pastSessions[index];
          return _buildHistoryCard(session)
              .animate(delay: Duration(milliseconds: index * 100))
              .fadeIn()
              .slideX(begin: -0.2, end: 0);
        },
      ),
    );
  }

  Widget _buildHistoryCard(ParkingSession session) {
    final duration = session.elapsedTime;
    final cost = session.totalCost ?? 0.0;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Vehicle Icon
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingM),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surfaceLight,
                ),
                child: const Icon(
                  Icons.directions_car_rounded,
                  color: AppColors.primaryCyberBlue,
                ),
              ),
              const SizedBox(width: AppConstants.spacingL),

              // Vehicle Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.vehicle.displayName,
                      style: AppTextStyles.titleMedium,
                    ),
                    const SizedBox(height: AppConstants.spacingXS),
                    Text(
                      session.vehicle.licensePlate,
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),

              // Status
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingM,
                  vertical: AppConstants.spacingS,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppConstants.radiusCircle),
                  border: Border.all(color: AppColors.success, width: 1),
                ),
                child: Text(
                  'COMPLETED',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),

          // Session Details
          Row(
            children: [
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.local_parking_rounded,
                  label: 'Slot',
                  value: session.slotNumber,
                ),
              ),
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.access_time_rounded,
                  label: 'Duration',
                  value: DateTimeUtils.getDurationString(duration),
                ),
              ),
              if (cost > 0)
                Expanded(
                  child: _buildDetailItem(
                    icon: Icons.payments_outlined,
                    label: 'Cost',
                    value: '\$${cost.toStringAsFixed(2)}',
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingM),

          // Date
          Text(
            DateTimeUtils.formatDateTime(session.startTime),
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, size: AppConstants.iconS, color: AppColors.textSecondary),
        const SizedBox(height: AppConstants.spacingXS),
        Text(label, style: AppTextStyles.labelSmall),
        const SizedBox(height: AppConstants.spacingXS),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.primaryCyberBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return const EmptyState(
      icon: Icons.history_rounded,
      title: 'No History',
      message: 'Your parking history will appear here.',
    );
  }
}
