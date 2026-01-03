import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/date_time_utils.dart';

/// Guest parking screen
class GuestParkingScreen extends StatefulWidget {
  const GuestParkingScreen({Key? key}) : super(key: key);

  @override
  State<GuestParkingScreen> createState() => _GuestParkingScreenState();
}

class _GuestParkingScreenState extends State<GuestParkingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _guestNameController = TextEditingController();
  final _guestPhoneController = TextEditingController();
  final _vehicleMakeController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _licensePlateController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _scheduledDate;
  bool _isLoading = false;

  @override
  void dispose() {
    _guestNameController.dispose();
    _guestPhoneController.dispose();
    _vehicleMakeController.dispose();
    _vehicleModelController.dispose();
    _licensePlateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    // TODO: Submit to backend
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Guest parking request submitted!'),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      'Guest Parking',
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Info Card
                        GlassCard(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(AppConstants.spacingM),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.success.withOpacity(0.2),
                                ),
                                child: const Icon(
                                  Icons.person_add_rounded,
                                  color: AppColors.accentElectricGreen,
                                ),
                              ),
                              const SizedBox(width: AppConstants.spacingL),
                              Expanded(
                                child: Text(
                                  'Request parking for a guest or quick drop-off',
                                  style: AppTextStyles.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .fadeIn()
                            .slideY(begin: 0.2, end: 0),
                        const SizedBox(height: AppConstants.spacingXL),

                        // Guest Information
                        Text(
                          'Guest Information',
                          style: AppTextStyles.titleLarge,
                        ),
                        const SizedBox(height: AppConstants.spacingL),

                        GlassCard(
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _guestNameController,
                                decoration: const InputDecoration(
                                  labelText: 'Guest Name',
                                  prefixIcon: Icon(Icons.person_outlined),
                                ),
                                validator: Validators.validateName,
                              ),
                              const SizedBox(height: AppConstants.spacingL),
                              TextFormField(
                                controller: _guestPhoneController,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  labelText: 'Guest Phone',
                                  prefixIcon: Icon(Icons.phone_outlined),
                                ),
                                validator: Validators.validatePhone,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingXL),

                        // Vehicle Information
                        Text(
                          'Vehicle Information',
                          style: AppTextStyles.titleLarge,
                        ),
                        const SizedBox(height: AppConstants.spacingL),

                        GlassCard(
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _vehicleMakeController,
                                decoration: const InputDecoration(
                                  labelText: 'Vehicle Make',
                                  hintText: 'e.g., Toyota',
                                  prefixIcon: Icon(Icons.directions_car_outlined),
                                ),
                                validator: (v) => Validators.validateRequired(v, 'Make'),
                              ),
                              const SizedBox(height: AppConstants.spacingL),
                              TextFormField(
                                controller: _vehicleModelController,
                                decoration: const InputDecoration(
                                  labelText: 'Vehicle Model',
                                  hintText: 'e.g., Camry',
                                  prefixIcon: Icon(Icons.drive_eta_outlined),
                                ),
                                validator: (v) => Validators.validateRequired(v, 'Model'),
                              ),
                              const SizedBox(height: AppConstants.spacingL),
                              TextFormField(
                                controller: _licensePlateController,
                                decoration: const InputDecoration(
                                  labelText: 'License Plate',
                                  prefixIcon: Icon(Icons.confirmation_number_outlined),
                                ),
                                validator: Validators.validateLicensePlate,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingXL),

                        // Schedule
                        Text(
                          'Schedule (Optional)',
                          style: AppTextStyles.titleLarge,
                        ),
                        const SizedBox(height: AppConstants.spacingL),

                        GlassCard(
                          onTap: () => _selectDate(context),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_outlined),
                              const SizedBox(width: AppConstants.spacingL),
                              Expanded(
                                child: Text(
                                  _scheduledDate == null
                                      ? 'Select arrival date/time'
                                      : DateTimeUtils.formatDateTime(_scheduledDate!),
                                  style: AppTextStyles.bodyMedium,
                                ),
                              ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingXL),

                        // Notes
                        Text(
                          'Additional Notes',
                          style: AppTextStyles.titleLarge,
                        ),
                        const SizedBox(height: AppConstants.spacingL),

                        GlassCard(
                          child: TextFormField(
                            controller: _notesController,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              hintText: 'Any special instructions or notes...',
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingXXL),

                        // Submit Button
                        GradientButton(
                          text: 'SUBMIT REQUEST',
                          onPressed: _handleSubmit,
                          isLoading: _isLoading,
                          width: double.infinity,
                          icon: Icons.send_rounded,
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

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (pickedDate != null && mounted) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (pickedTime != null) {
        setState(() {
          _scheduledDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }
}
