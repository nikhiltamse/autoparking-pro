import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/empty_state.dart';
import '../providers/vehicle_provider.dart';
import '../providers/parking_provider.dart';
import 'park_car_screen.dart';

/// Vehicle selection screen for parking
class VehicleSelectionScreen extends StatefulWidget {
  const VehicleSelectionScreen({Key? key}) : super(key: key);

  @override
  State<VehicleSelectionScreen> createState() => _VehicleSelectionScreenState();
}

class _VehicleSelectionScreenState extends State<VehicleSelectionScreen> {
  String? _selectedVehicleId;

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  Future<void> _loadVehicles() async {
    final vehicleProvider = context.read<VehicleProvider>();
    await vehicleProvider.loadVehicles();
    
    // Auto-select default vehicle
    if (vehicleProvider.defaultVehicle != null) {
      setState(() {
        _selectedVehicleId = vehicleProvider.defaultVehicle!.id;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicleProvider = context.watch<VehicleProvider>();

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
                      'Select Vehicle',
                      style: AppTextStyles.headlineMedium,
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: vehicleProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : vehicleProvider.hasVehicles
                        ? _buildVehicleList(vehicleProvider)
                        : _buildEmptyState(),
              ),

              // Continue Button
              if (_selectedVehicleId != null)
                Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingL),
                  child: GradientButton(
                    text: 'CONTINUE',
                    onPressed: () => _handleContinue(),
                    width: double.infinity,
                    icon: Icons.arrow_forward,
                  )
                      .animate()
                      .slideY(begin: 0.5, end: 0)
                      .fadeIn(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVehicleList(VehicleProvider vehicleProvider) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      itemCount: vehicleProvider.vehicles.length,
      itemBuilder: (context, index) {
        final vehicle = vehicleProvider.vehicles[index];
        final isSelected = vehicle.id == _selectedVehicleId;

        return GlassCard(
          margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
          onTap: () {
            setState(() {
              _selectedVehicleId = vehicle.id;
            });
          },
          child: Row(
            children: [
              // Selection Radio
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primaryCyberBlue
                        : AppColors.borderLight,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? Center(
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryCyberBlue,
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: AppConstants.spacingL),

              // Vehicle Icon
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingM),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isSelected
                      ? AppColors.primaryGradient
                      : LinearGradient(
                          colors: [
                            AppColors.surfaceLight,
                            AppColors.surfaceLight,
                          ],
                        ),
                ),
                child: Icon(
                  Icons.directions_car_rounded,
                  color: isSelected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: AppConstants.spacingL),

              // Vehicle Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.displayName,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: isSelected
                            ? AppColors.primaryCyberBlue
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingXS),
                    Text(
                      vehicle.licensePlate,
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(height: AppConstants.spacingXS),
                    Text(
                      vehicle.color,
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),

              // Default Badge
              if (vehicle.isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingS,
                    vertical: AppConstants.spacingXS,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(AppConstants.radiusS),
                  ),
                  child: Text(
                    'DEFAULT',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.success,
                    ),
                  ),
                ),
            ],
          ),
        )
            .animate(delay: Duration(milliseconds: index * 100))
            .fadeIn()
            .slideX(begin: -0.2, end: 0);
      },
    );
  }

  Widget _buildEmptyState() {
    return EmptyState(
      icon: Icons.directions_car_outlined,
      title: 'No Vehicles',
      message: 'You need to add a vehicle before parking.',
      actionText: 'ADD VEHICLE',
      onAction: () {
        // TODO: Navigate to add vehicle
      },
    );
  }

  void _handleContinue() {
    if (_selectedVehicleId == null) return;

    final vehicleProvider = context.read<VehicleProvider>();
    final selectedVehicle = vehicleProvider.getVehicleById(_selectedVehicleId!);

    if (selectedVehicle != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ParkCarScreen(vehicle: selectedVehicle),
        ),
      );
    }
  }
}
