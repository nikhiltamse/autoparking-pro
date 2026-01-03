import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';
import 'storage_service.dart';

/// Biometric authentication service
class BiometricService {
  final LocalAuthentication _localAuth;
  final StorageService _storageService;

  BiometricService({required StorageService storageService})
      : _localAuth = LocalAuthentication(),
        _storageService = storageService;

  /// Check if device supports biometric authentication
  Future<bool> canCheckBiometrics() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } on PlatformException {
      return false;
    }
  }

  /// Get available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } on PlatformException {
      return [];
    }
  }

  /// Authenticate using biometrics
  Future<bool> authenticate({
    String reason = 'Please authenticate to access AutoParking',
  }) async {
    try {
      final isAuthenticated = await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
      return isAuthenticated;
    } on PlatformException catch (e) {
      print('Biometric authentication error: ${e.message}');
      return false;
    }
  }

  /// Enable biometric authentication
  Future<bool> enableBiometric() async {
    try {
      // Check if biometric is available
      final canCheck = await canCheckBiometrics();
      if (!canCheck) return false;

      // Authenticate to enable
      final authenticated = await authenticate(
        reason: 'Authenticate to enable biometric login',
      );

      if (authenticated) {
        await _storageService.enableBiometric(true);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Disable biometric authentication
  Future<void> disableBiometric() async {
    await _storageService.enableBiometric(false);
  }

  /// Check if biometric is enabled
  Future<bool> isBiometricEnabled() async {
    return await _storageService.isBiometricEnabled();
  }

  /// Get biometric type name
  String getBiometricTypeName(BiometricType type) {
    switch (type) {
      case BiometricType.face:
        return 'Face ID';
      case BiometricType.fingerprint:
        return 'Fingerprint';
      case BiometricType.iris:
        return 'Iris';
      case BiometricType.strong:
        return 'Strong Biometric';
      case BiometricType.weak:
        return 'Weak Biometric';
    }
  }
}
