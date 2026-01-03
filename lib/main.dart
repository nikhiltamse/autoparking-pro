import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/constants/firebase_config.dart';
import 'data/services/api_service.dart';
import 'data/services/auth_service.dart';
import 'data/services/storage_service.dart';
import 'data/services/biometric_service.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/vehicle_provider.dart';
import 'presentation/providers/parking_provider.dart';
import 'presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: FirebaseConfig.apiKey,
        authDomain: FirebaseConfig.authDomain,
        projectId: FirebaseConfig.projectId,
        storageBucket: FirebaseConfig.storageBucket,
        messagingSenderId: FirebaseConfig.messagingSenderId,
        appId: FirebaseConfig.appId,
      ),
    );
  } catch (e) {
    print('Firebase initialization error: $e');
  }
  
  // TODO: Initialize notifications
  // await NotificationService.initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Initialize services
    final apiService = ApiService();
    final storageService = StorageService();
    final authService = AuthService(
      apiService: apiService,
      storageService: storageService,
    );
    final biometricService = BiometricService(
      storageService: storageService,
    );

    return MultiProvider(
      providers: [
        // Services
        Provider<ApiService>.value(value: apiService),
        Provider<StorageService>.value(value: storageService),
        Provider<AuthService>.value(value: authService),
        Provider<BiometricService>.value(value: biometricService),
        
        // Providers
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            authService: authService,
            biometricService: biometricService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => VehicleProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => ParkingProvider(apiService: apiService),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
