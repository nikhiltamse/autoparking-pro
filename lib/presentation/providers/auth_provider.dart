import 'package:flutter/foundation.dart';
import '../../data/models/user.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/biometric_service.dart';
import '../../core/errors/exceptions.dart';

/// Authentication state
enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

/// Authentication provider
class AuthProvider with ChangeNotifier {
  final AuthService _authService;
  final BiometricService _biometricService;

  AuthState _state = AuthState.initial;
  User? _currentUser;
  String? _errorMessage;
  bool _isBiometricAvailable = false;
  bool _isBiometricEnabled = false;

  AuthProvider({
    required AuthService authService,
    required BiometricService biometricService,
  })  : _authService = authService,
        _biometricService = biometricService {
    _initialize();
  }

  // Getters
  AuthState get state => _state;
  User? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated;
  bool get isLoading => _state == AuthState.loading;
  bool get isBiometricAvailable => _isBiometricAvailable;
  bool get isBiometricEnabled => _isBiometricEnabled;

  /// Initialize provider
  Future<void> _initialize() async {
    _isBiometricAvailable = await _biometricService.canCheckBiometrics();
    _isBiometricEnabled = await _biometricService.isBiometricEnabled();
    await checkAuthStatus();
  }

  /// Check authentication status
  Future<void> checkAuthStatus() async {
    try {
      _setState(AuthState.loading);
      final user = await _authService.getCurrentUser();
      
      if (user != null) {
        _currentUser = user;
        _setState(AuthState.authenticated);
      } else {
        _setState(AuthState.unauthenticated);
      }
    } catch (e) {
      _setState(AuthState.unauthenticated);
    }
  }

  /// Login with email and password
  Future<bool> loginWithEmail(String email, String password) async {
    try {
      _setState(AuthState.loading);
      _currentUser = await _authService.loginWithEmail(email, password);
      _errorMessage = null;
      _setState(AuthState.authenticated);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _errorMessage = 'Login failed. Please try again.';
      _setState(AuthState.error);
      return false;
    }
  }

  /// Register with email and password
  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String inviteCode,
  }) async {
    try {
      _setState(AuthState.loading);
      _currentUser = await _authService.registerWithEmail(
        email: email,
        password: password,
        name: name,
        phone: phone,
        inviteCode: inviteCode,
      );
      _errorMessage = null;
      _setState(AuthState.authenticated);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _errorMessage = 'Registration failed. Please try again.';
      _setState(AuthState.error);
      return false;
    }
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    try {
      _setState(AuthState.loading);
      _currentUser = await _authService.signInWithGoogle();
      _errorMessage = null;
      _setState(AuthState.authenticated);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _errorMessage = 'Google sign in failed. Please try again.';
      _setState(AuthState.error);
      return false;
    }
  }

  /// Authenticate with biometric
  Future<bool> authenticateWithBiometric() async {
    try {
      final authenticated = await _biometricService.authenticate();
      if (authenticated) {
        // User authenticated, now login with stored credentials
        await checkAuthStatus();
        return _state == AuthState.authenticated;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Biometric authentication failed';
      return false;
    }
  }

  /// Enable biometric authentication
  Future<bool> enableBiometric() async {
    try {
      final enabled = await _biometricService.enableBiometric();
      if (enabled) {
        _isBiometricEnabled = true;
        notifyListeners();
      }
      return enabled;
    } catch (e) {
      return false;
    }
  }

  /// Disable biometric authentication
  Future<void> disableBiometric() async {
    await _biometricService.disableBiometric();
    _isBiometricEnabled = false;
    notifyListeners();
  }

  /// Logout
  Future<void> logout() async {
    try {
      await _authService.logout();
      _currentUser = null;
      _errorMessage = null;
      _setState(AuthState.unauthenticated);
    } catch (e) {
      _errorMessage = 'Logout failed';
      notifyListeners();
    }
  }

  /// Set state
  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    if (_state == AuthState.error) {
      _setState(AuthState.unauthenticated);
    }
  }
}
