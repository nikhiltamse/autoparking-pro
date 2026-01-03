import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/utils/validators.dart';
import '../providers/vehicle_provider.dart';

/// Add vehicle screen
class AddVehicleScreen extends StatefulWidget {
  const AddVehicleScreen({Key? key}) : super(key: key);

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _makeController = TextEditingController();
  final _modelController = TextEditingController();
  final _colorController = TextEditingController();
  final _licensePlateController = TextEditingController();
  final _yearController = TextEditingController();
  bool _isDefault = false;

  @override
  void dispose() {
    _makeController.dispose();
    _modelController.dispose();
    _colorController.dispose();
    _licensePlateController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  Future<void> _handleAddVehicle() async {
    if (!_formKey.currentState!.validate()) return;

    final vehicleProvider = context.read<VehicleProvider>();
    final success = await vehicleProvider.addVehicle(
      make: _makeController.text.trim(),
      model: _modelController.text.trim(),
      color: _colorController.text.trim(),
      licensePlate: _licensePlateController.text.trim(),
      year: _yearController.text.trim(),
      isDefault: _isDefault,
    );

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vehicle added successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              vehicleProvider.errorMessage ?? 'Failed to add vehicle',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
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
                      'Add Vehicle',
                      style: AppTextStyles.headlineMedium,
                    ),
                  ],
                ),
              ),

              // Form
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppConstants.spacingL),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        GlassCard(
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _makeController,
                                decoration: const InputDecoration(
                                  labelText: 'Make',
                                  hintText: 'e.g., Toyota',
                                  prefixIcon: Icon(Icons.directions_car_outlined),
                                ),
                                validator: (v) => Validators.validateRequired(v, 'Make'),
                              ),
                              const SizedBox(height: AppConstants.spacingL),
                              TextFormField(
                                controller: _modelController,
                                decoration: const InputDecoration(
                                  labelText: 'Model',
                                  hintText: 'e.g., Camry',
                                  prefixIcon: Icon(Icons.drive_eta_outlined),
                                ),
                                validator: (v) => Validators.validateRequired(v, 'Model'),
                              ),
                              const SizedBox(height: AppConstants.spacingL),
                              TextFormField(
                                controller: _colorController,
                                decoration: const InputDecoration(
                                  labelText: 'Color',
                                  hintText: 'e.g., Black',
                                  prefixIcon: Icon(Icons.palette_outlined),
                                ),
                                validator: (v) => Validators.validateRequired(v, 'Color'),
                              ),
                              const SizedBox(height: AppConstants.spacingL),
                              TextFormField(
                                controller: _licensePlateController,
                                decoration: const InputDecoration(
                                  labelText: 'License Plate',
                                  hintText: 'e.g., ABC 1234',
                                  prefixIcon: Icon(Icons.confirmation_number_outlined),
                                ),
                                validator: Validators.validateLicensePlate,
                              ),
                              const SizedBox(height: AppConstants.spacingL),
                              TextFormField(
                                controller: _yearController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Year (Optional)',
                                  hintText: 'e.g., 2023',
                                  prefixIcon: Icon(Icons.calendar_today_outlined),
                                ),
                              ),
                              const SizedBox(height: AppConstants.spacingL),
                              CheckboxListTile(
                                value: _isDefault,
                                onChanged: (value) {
                                  setState(() {
                                    _isDefault = value ?? false;
                                  });
                                },
                                title: const Text('Set as default vehicle'),
                                contentPadding: EdgeInsets.zero,
                                activeColor: AppColors.primaryCyberBlue,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingXL),
                        GradientButton(
                          text: 'ADD VEHICLE',
                          onPressed: _handleAddVehicle,
                          isLoading: vehicleProvider.isLoading,
                          width: double.infinity,
                          icon: Icons.add,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
