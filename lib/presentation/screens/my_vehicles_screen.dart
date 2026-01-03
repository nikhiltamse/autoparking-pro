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
import 'add_vehicle_screen.dart';

/// My vehicles screen
class MyVehiclesScreen extends StatefulWidget {
  const MyVehiclesScreen({Key? key}) : super(key: key);

  @override
  State<MyVehiclesScreen> createState() => _MyVehiclesScreenState();
}

class _MyVehiclesScreenState extends State<MyVehiclesScreen> {
  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  Future<void> _loadVehicles() async {
    await context.read<VehicleProvider>().loadVehicles();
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
                    Expanded(
                      child: Text(
                        'My Vehicles',
                        style: AppTextStyles.headlineMedium,
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddVehicleScreen(),
                          ),
                        );
                        _loadVehicles();
                      },
                      icon: const Icon(Icons.add_circle_outline),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVehicleList(VehicleProvider vehicleProvider) {
    return RefreshIndicator(
      onRefresh: _loadVehicles,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        itemCount: vehicleProvider.vehicles.length,
        itemBuilder: (context, index) {
          final vehicle = vehicleProvider.vehicles[index];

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
                        gradient: AppColors.primaryGradient,
                      ),
                      child: const Icon(
                        Icons.directions_car_rounded,
                        color: AppColors.textPrimary,
                        size: AppConstants.iconL,
                      ),
                    ),
                    const SizedBox(width: AppConstants.spacingL),

                    // Vehicle Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  vehicle.displayName,
                                  style: AppTextStyles.titleMedium,
                                ),
                              ),
                              if (vehicle.isDefault)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppConstants.spacingS,
                                    vertical: AppConstants.spacingXS,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.radiusS,
                                    ),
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
                          const SizedBox(height: AppConstants.spacingXS),
                          Text(
                            vehicle.licensePlate,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.primaryCyberBlue,
                            ),
                          ),
                          const SizedBox(height: AppConstants.spacingXS),
                          Text(
                            '${vehicle.year ?? ''} • ${vehicle.color}',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),

                    // More Menu
                    PopupMenuButton(
                      icon: const Icon(Icons.more_vert),
                      itemBuilder: (context) => [
                        if (!vehicle.isDefault)
                          PopupMenuItem(
                            child: const Text('Set as Default'),
                            onTap: () async {
                              await vehicleProvider.setDefaultVehicle(vehicle.id);
                            },
                          ),
                        PopupMenuItem(
                          child: const Text('Delete'),
                          onTap: () {
                            _showDeleteDialog(vehicle.id, vehicleProvider);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          )
              .animate(delay: Duration(milliseconds: index * 100))
              .fadeIn()
              .slideX(begin: -0.2, end: 0);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return EmptyState(
      icon: Icons.directions_car_outlined,
      title: 'No Vehicles',
      message: 'Add your first vehicle to start parking.',
      actionText: 'ADD VEHICLE',
      onAction: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddVehicleScreen()),
        );
        _loadVehicles();
      },
    );
  }

  void _showDeleteDialog(String vehicleId, VehicleProvider vehicleProvider) {
    Future.delayed(Duration.zero, () {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete Vehicle'),
          content: const Text(
            'Are you sure you want to delete this vehicle?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final success = await vehicleProvider.deleteVehicle(vehicleId);
                if (mounted && success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Vehicle deleted'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
              child: const Text('DELETE'),
            ),
          ],
        ),
      );
    });
  }
}
