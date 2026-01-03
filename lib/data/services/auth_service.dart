import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/errors/exceptions.dart';
import '../models/user.dart';
import 'api_service.dart';
import 'storage_service.dart';

/// Authentication service
class AuthService {
  final ApiService _apiService;
  final StorageService _storageService;
  final firebase_auth.FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  AuthService({
    required ApiService apiService,
    required StorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService,
        _firebaseAuth = firebase_auth.FirebaseAuth.instance,
        _googleSignIn = GoogleSignIn(
          scopes: ['email', 'profile'],
        );

  /// Login with email and password
  Future<User> loginWithEmail(String email, String password) async {
    try {
      final response = await _apiService.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final token = data['token'] ?? data['access_token'];
        final user = User.fromJson(data['user']);

        // Save auth data
        await _storageService.saveAuthToken(token);
        await _storageService.saveUserId(user.id);
        await _storageService.saveUserEmail(user.email);
        _apiService.setAuthToken(token);

        return user;
      } else {
        throw AuthException('Login failed');
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw AuthException('Login failed: ${e.toString()}');
    }
  }

  /// Register with email and password
  Future<User> registerWithEmail({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String inviteCode,
  }) async {
    try {
      final response = await _apiService.post(
        ApiEndpoints.register,
        data: {
          'email': email,
          'password': password,
          'name': name,
          'phone': phone,
          'invite_code': inviteCode,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        final token = data['token'] ?? data['access_token'];
        final user = User.fromJson(data['user']);

        // Save auth data
        await _storageService.saveAuthToken(token);
        await _storageService.saveUserId(user.id);
        await _storageService.saveUserEmail(user.email);
        _apiService.setAuthToken(token);

        return user;
      } else {
        throw AuthException('Registration failed');
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw AuthException('Registration failed: ${e.toString()}');
    }
  }

  /// Sign in with Google
  Future<User> signInWithGoogle() async {
    try {
      // Trigger Google Sign In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        throw AuthException('Google sign in cancelled');
      }

      // Obtain auth details
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create Firebase credential
      final credential = firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase
      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        throw AuthException('Firebase authentication failed');
      }

      // Get Firebase ID token
      final idToken = await firebaseUser.getIdToken();

      // Send to backend for verification
      final response = await _apiService.post(
        ApiEndpoints.googleAuth,
        data: {
          'id_token': idToken,
          'email': firebaseUser.email,
          'name': firebaseUser.displayName,
          'photo_url': firebaseUser.photoURL,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        final token = data['token'] ?? data['access_token'];
        final user = User.fromJson(data['user']);

        // Save auth data
        await _storageService.saveAuthToken(token);
        await _storageService.saveUserId(user.id);
        await _storageService.saveUserEmail(user.email);
        _apiService.setAuthToken(token);

        return user;
      } else {
        throw AuthException('Google authentication failed');
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw AuthException('Google sign in failed: ${e.toString()}');
    }
  }

  /// Get current user
  Future<User?> getCurrentUser() async {
    try {
      final token = await _storageService.getAuthToken();
      if (token == null) return null;

      _apiService.setAuthToken(token);
      
      final response = await _apiService.get(ApiEndpoints.me);
      
      if (response.statusCode == 200) {
        return User.fromJson(response.data['user'] ?? response.data);
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      // Call backend logout endpoint
      await _apiService.post(ApiEndpoints.logout);
    } catch (e) {
      // Continue with local logout even if backend fails
    }

    // Sign out from Google
    await _googleSignIn.signOut();
    
    // Sign out from Firebase
    await _firebaseAuth.signOut();
    
    // Clear local storage
    await _storageService.clearAuthData();
    _apiService.setAuthToken(null);
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await _storageService.getAuthToken();
    return token != null;
  }

  /// Refresh token (if backend supports it)
  Future<void> refreshToken() async {
    try {
      final refreshToken = await _storageService.getRefreshToken();
      if (refreshToken == null) throw AuthException('No refresh token');

      final response = await _apiService.post(
        ApiEndpoints.refreshToken,
        data: {'refresh_token': refreshToken},
      );

      if (response.statusCode == 200) {
        final token = response.data['token'] ?? response.data['access_token'];
        await _storageService.saveAuthToken(token);
        _apiService.setAuthToken(token);
      }
    } catch (e) {
      throw AuthException('Token refresh failed');
    }
  }
}
