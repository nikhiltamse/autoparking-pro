# 🚗 AutoParking Pro

**Professional Automated Parking Management System**

A cutting-edge Flutter application for automated parking facilities with smart vehicle management, real-time tracking, and seamless user experience.

[![Flutter](https://img.shields.io/badge/Flutter-3.10.3-02569B?logo=flutter)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Integrated-FFCA28?logo=firebase)](https://firebase.google.com)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

## ✨ Features

### 🔐 Authentication
- ✅ Email/Password authentication
- ✅ Google Sign-In integration (Firebase)
- ✅ Biometric authentication (Face ID/Fingerprint)
- ✅ Invite-only registration system
- ✅ Secure token management
- ✅ Auto-login with stored credentials

### 🚙 Parking Management
- ✅ Park vehicles with automated system
- ✅ Real-time vehicle tracking
- ✅ QR code parking tickets
- ✅ Schedule vehicle retrieval
- ✅ Emergency retrieval
- ✅ Multiple vehicle support
- ✅ Active session carousel

### 📊 History & Analytics
- ✅ View parking history
- ✅ Session details (duration, cost, slot)
- ✅ Completed sessions list
- ✅ Pull-to-refresh
- ✅ Empty state handling

### 🚗 Vehicle Management
- ✅ Add/Edit/Delete vehicles
- ✅ Vehicle profiles with details
- ✅ Set default vehicle
- ✅ License plate tracking
- ✅ Vehicle history

### 👥 Guest Management
- ✅ Guest parking requests
- ✅ Guest form with validation
- ✅ Schedule date/time picker
- ✅ Additional notes field
- ✅ Submit to backend

### 🎨 Design
- ✅ Tech-forward UI design (Cyber Blue + Neon Purple theme)
- ✅ Dark mode optimized
- ✅ Smooth animations (200-400ms transitions)
- ✅ Glassmorphism effects
- ✅ Responsive layouts
- ✅ Skeleton loading states
- ✅ Empty states with actions

### 🔔 Notifications
- ✅ Firebase push notifications
- 🔄 Real-time WebSocket updates (coming soon)
- ✅ In-app notifications
- ✅ Parking status alerts

## 🏗️ Architecture

**Clean Architecture** with:
- **Presentation Layer**: UI, Widgets, Providers (State Management)
- **Domain Layer**: Business logic, Entities
- **Data Layer**: API services, Models, Repositories
- **Core**: Constants, Theme, Utils, Shared widgets

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (^3.10.3)
- Dart SDK
- Firebase account
- Android Studio / Xcode
- Backend API running (https://autoparking-backend.onrender.com)

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/nikhiltamse/autoparking-pro.git
cd autoparking-pro
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Configure Firebase**
- Add `google-services.json` to `android/app/`
- Add `GoogleService-Info.plist` to `ios/Runner/`
- Firebase config is already in `lib/core/constants/firebase_config.dart`

4. **Run the app**
```bash
# For Android/iOS
flutter run

# For web
flutter run -d chrome
```

## 📱 Screens & Features

### ✅ Completed Screens
1. **Splash Screen** - Animated logo with 3s delay
2. **Welcome Screen** - Onboarding with animations
3. **Login Screen** - Email, Google, Biometric options
4. **Register Screen** - Full form with invite code
5. **Dashboard** - Active sessions, quick actions, car carousel
6. **Vehicle Selection** - Choose vehicle for parking
7. **Park Car** - Start parking & generate QR ticket
8. **My Vehicles** - List, add, edit, delete vehicles
9. **Add Vehicle** - Complete vehicle form
10. **Profile** - User info, settings, logout
11. **Guest Parking** - Request parking for guests
12. **Parking History** - View completed sessions

### 🎉 All Features Complete!

## 📊 Current Status

| Component | Status | Progress |
|-----------|--------|----------|
| Foundation | ✅ Complete | 100% |
| Theme System | ✅ Complete | 100% |
| Data Models | ✅ Complete | 100% |
| Services | ✅ Complete | 100% |
| Auth System | ✅ Complete | 100% |
| Providers | ✅ Complete | 100% |
| Dashboard | ✅ Complete | 100% |
| Parking Flow | ✅ Complete | 100% |
| Vehicle Management | ✅ Complete | 100% |
| Profile | ✅ Complete | 100% |
| Guest Parking | ✅ Complete | 100% |
| History | ✅ Complete | 100% |
| **Overall** | ✅ **MVP Complete** | **100%** |

## 🛠️ Tech Stack

- **Framework**: Flutter
- **Language**: Dart
- **State Management**: Provider
- **Backend**: FastAPI (Python)
- **Database**: MongoDB
- **Real-time**: WebSockets (planned)
- **Auth**: Firebase Authentication
- **Notifications**: Firebase Cloud Messaging
- **Storage**: Flutter Secure Storage
- **HTTP Client**: Dio
- **Animations**: flutter_animate, Lottie
- **QR Codes**: qr_flutter

## 📦 Key Dependencies

```yaml
dependencies:
  provider: ^6.1.2              # State management
  firebase_auth: ^4.16.0        # Authentication
  google_sign_in: ^6.2.1        # Google OAuth
  local_auth: ^2.2.0            # Biometric auth
  dio: ^5.4.0                   # HTTP client
  flutter_secure_storage: ^9.0.0 # Secure storage
  qr_flutter: ^4.1.0            # QR code generation
  lottie: ^3.1.0                # Animations
  shimmer: ^3.0.0               # Loading skeletons
  google_fonts: ^6.1.0          # Typography
  cached_network_image: ^3.3.0  # Image caching
```

## 🎨 Design System

### Colors
- **Primary**: Cyber Blue (#00D9FF)
- **Secondary**: Neon Purple (#9D4EDD)
- **Accent**: Electric Green (#39FF14)
- **Background**: Dark Navy (#0A0E27)
- **Surface**: Light Navy (#1E2139)

### Typography
- **Display**: Space Grotesk (Bold, futuristic)
- **Body**: Poppins (Clean, readable)
- **Sizes**: 10px - 57px scale

### Features
- 8px grid system spacing
- 200-400ms animation transitions
- Glassmorphism with blur effects
- Gradient buttons with glow
- Skeleton loaders
- Smooth page transitions

## 🔐 Security

- ✅ Secure token storage (Flutter Secure Storage)
- ✅ Biometric authentication
- ✅ Encrypted local storage
- ✅ Firebase authentication
- ✅ API key protection
- 🔄 Certificate pinning (planned)

## 📱 Platform Support

- ✅ Android
- ✅ iOS  
- ✅ Web
- ❌ Windows (not tested)
- ❌ macOS (not tested)
- ❌ Linux (not tested)

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Widget tests
flutter test test/widget_test.dart

# Integration tests
flutter test integration_test/
```

## 🚀 Building for Production

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

## 📝 Environment Variables

Required environment variables (already configured):
- `REACT_APP_BACKEND_URL`: Backend API URL
- Firebase credentials (in firebase_config.dart)

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Developer

Built with ❤️ for AutoParking by [Nikhil Tamse](https://github.com/nikhiltamse)

## 📞 Support

For issues and feature requests:
- GitHub Issues: [Create an issue](https://github.com/nikhiltamse/autoparking-pro/issues)
- Email: support@autoparking.com

## 🎯 Roadmap

- [x] Authentication system
- [x] Dashboard with active sessions
- [x] Vehicle management
- [x] Park car flow
- [x] QR code generation
- [x] Guest parking ✨ NEW
- [x] Parking history ✨ NEW
- [x] Profile & settings
- [ ] Real-time WebSocket updates
- [ ] Push notification actions
- [ ] Schedule retrieval
- [ ] Payment integration (optional)
- [ ] Analytics dashboard
- [ ] Admin panel

## 📸 Screenshots

Coming soon...

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase for authentication services
- All open-source contributors

---

**Made with Flutter 💙**
