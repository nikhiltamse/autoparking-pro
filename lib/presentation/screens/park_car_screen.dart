import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../data/models/vehicle.dart';
import '../providers/parking_provider.dart';
import 'dashboard_screen.dart';

/// Park car screen with QR code display
class ParkCarScreen extends StatefulWidget {
  final Vehicle vehicle;

  const ParkCarScreen({Key? key, required this.vehicle}) : super(key: key);

  @override
  State<ParkCarScreen> createState() => _ParkCarScreenState();
}

class _ParkCarScreenState extends State<ParkCarScreen> {
  bool _isParking = false;
  bool _isParked = false;
  String? _qrCode;
  String? _slotNumber;

  Future<void> _handleParkCar() async {
    setState(() {
      _isParking = true;
    });

    final parkingProvider = context.read<ParkingProvider>();
    final session = await parkingProvider.startParkingSession(widget.vehicle.id);

    if (mounted) {
      if (session != null) {
        setState(() {
          _isParked = true;
          _qrCode = session.qrCode ?? 'PARK-${session.id}';
          _slotNumber = session.slotNumber;
          _isParking = false;
        });
      } else {
        setState(() {
          _isParking = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to start parking session'),
            backgroundColor: AppColors.error,
          ),
        );
      }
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
                      _isParked ? 'Parking Ticket' : 'Park Your Car',
                      style: AppTextStyles.headlineMedium,
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppConstants.spacingL),
                  child: _isParked
                      ? _buildParkedView()
                      : _buildParkingView(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParkingView() {
    return Column(
      children: [
        // Vehicle Info Card
        GlassCard(
          child: Column(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.glowCyber,
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.directions_car_rounded,
                  size: 60,
                  color: AppColors.textPrimary,
                ),
              )
                  .animate(onPlay: (controller) => controller.repeat())
                  .shimmer(duration: const Duration(seconds: 2)),
              const SizedBox(height: AppConstants.spacingL),
              Text(
                widget.vehicle.displayName,
                style: AppTextStyles.headlineSmall,
              ),
              const SizedBox(height: AppConstants.spacingS),
              Text(
                widget.vehicle.licensePlate,
                style: AppTextStyles.bodyLarge,
              ),
              const SizedBox(height: AppConstants.spacingXS),
              Text(
                widget.vehicle.color,
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ),
        )
            .animate()
            .fadeIn()
            .scale(),
        const SizedBox(height: AppConstants.spacingXXL),

        // Instructions
        Text(
          'Ready to park?',
          style: AppTextStyles.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppConstants.spacingM),
        Text(
          'Tap the button below to start parking.\nYou\'ll receive a QR code for retrieval.',
          style: AppTextStyles.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppConstants.spacingXXL),

        // Park Button
        GradientButton(
          text: 'START PARKING',
          onPressed: _isParking ? null : _handleParkCar,
          isLoading: _isParking,
          width: double.infinity,
          icon: Icons.local_parking_rounded,
        ),
      ],
    );
  }

  Widget _buildParkedView() {
    return Column(
      children: [
        // Success Animation
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.success.withOpacity(0.2),
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            size: 60,
            color: AppColors.success,
          ),
        )
            .animate()
            .scale(duration: const Duration(milliseconds: 600))
            .fadeIn(),
        const SizedBox(height: AppConstants.spacingL),

        Text(
          'Successfully Parked!',
          style: AppTextStyles.headlineMedium.copyWith(
            color: AppColors.success,
          ),
        )
            .animate(delay: const Duration(milliseconds: 300))
            .fadeIn(),
        const SizedBox(height: AppConstants.spacingS),
        Text(
          'Slot #$_slotNumber',
          style: AppTextStyles.titleLarge.copyWith(
            color: AppColors.primaryCyberBlue,
          ),
        )
            .animate(delay: const Duration(milliseconds: 400))
            .fadeIn(),
        const SizedBox(height: AppConstants.spacingXXL),

        // QR Code Card
        GlassCard(
          child: Column(
            children: [
              Text(
                'Parking Ticket',
                style: AppTextStyles.titleLarge,
              ),
              const SizedBox(height: AppConstants.spacingL),
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingL),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
                child: QrImageView(
                  data: _qrCode ?? '',
                  version: QrVersions.auto,
                  size: 200,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: AppConstants.spacingL),
              Text(
                'Show this QR code to retrieve your vehicle',
                style: AppTextStyles.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        )
            .animate(delay: const Duration(milliseconds: 500))
            .fadeIn()
            .slideY(begin: 0.2, end: 0),
        const SizedBox(height: AppConstants.spacingXXL),

        // Done Button
        GradientButton(
          text: 'DONE',
          onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const DashboardScreen()),
              (route) => false,
            );
          },
          width: double.infinity,
          icon: Icons.check,
        ),
      ],
    );
  }
}
