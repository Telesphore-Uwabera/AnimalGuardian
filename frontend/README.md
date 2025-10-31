# AnimalGuardian Flutter App

A complete Flutter migration of the AnimalGuardian mobile app, maintaining the same features and styling as the original React Native version.

## 🚀 Features Implemented

### ✅ Completed Features
- **Authentication System**: Login, Signup, OTP verification with state management
- **Navigation**: Bottom tab navigation with 7 main sections
- **Theme System**: Material Design 3 with custom green theme (#2E7D32) matching original
- **Main Screens**: 
  - Home (Dashboard with quick actions and statistics)
  - Livestock (List view with placeholder screens for Add/Detail/Health Records)
  - Cases (Case reports with status and priority indicators)
  - Community (Posts, Videos, Chat tabs)
  - Market (Prices, Buy/Sell, Trends tabs)
  - Weather (Current weather, alerts, 7-day forecast)
  - Profile (User info and settings)

### 🏗️ Architecture
- **State Management**: Riverpod for robust state handling
- **Navigation**: GoRouter for type-safe navigation
- **Theme**: Material Design 3 with custom color scheme
- **Project Structure**: Feature-based modular architecture

```
lib/
├── core/
│   ├── constants/          # App constants and configuration
│   ├── models/            # Data models (User, etc.)
│   ├── providers/         # Global state providers
│   ├── routing/           # Navigation configuration
│   └── theme/             # App theme and styling
├── features/
│   ├── auth/              # Authentication screens
│   ├── home/              # Dashboard/home screen
│   ├── livestock/         # Livestock management
│   ├── cases/             # Case reporting system
│   ├── community/         # Community features
│   ├── market/            # Market information
│   ├── weather/           # Weather data and alerts
│   └── profile/           # User profile and settings
└── shared/
    └── presentation/      # Shared UI components
        └── widgets/       # Reusable widgets
```

## 📱 Screenshots Preview

The app maintains the same visual design as the React Native version:
- **Primary Color**: #2E7D32 (Green)
- **Material Design 3**: Modern, clean interface
- **Bottom Navigation**: 7 tabs matching original layout
- **Consistent Typography**: Roboto font family

## 🔧 Installation & Setup

### Prerequisites
- Flutter SDK (>=3.10.0)
- Dart SDK (>=3.0.0)
- Android Studio / VS Code with Flutter extensions

### Running the App
```bash
# Navigate to Flutter project directory
cd animal_guardian_flutter

# Get dependencies
flutter pub get

# Run on connected device/emulator
flutter run
```

### Building for Production
```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS (requires Xcode on macOS)
flutter build ios --release
```

## 🔗 Backend Integration

### Django REST API Connection
The app is configured to connect to the existing Django backend:

**Base URL Configuration** (in `lib/core/constants/app_constants.dart`):
```dart
static const String baseUrl = 'http://localhost:8000/api';
```

**API Endpoints Ready**:
- `/auth/login/` - User authentication
- `/auth/signup/` - User registration  
- `/auth/verify-otp/` - OTP verification
- `/livestock/` - Livestock management
- `/cases/` - Case reporting
- `/notifications/` - Push notifications
- `/community/` - Community features
- `/market/` - Market data
- `/weather/` - Weather information

### Next Steps for API Integration
1. Update `baseUrl` in constants to point to your backend server
2. Implement HTTP service layer using Dio
3. Create data models matching your Django serializers
4. Add API repositories for each feature
5. Connect Riverpod providers to API services

## 📦 Dependencies

### Core Packages
- `flutter_riverpod`: State management
- `go_router`: Navigation and routing
- `material_design_icons_flutter`: Extended icon set

### Networking & Storage
- `http` & `dio`: HTTP client for API calls
- `shared_preferences`: Local data storage
- `flutter_secure_storage`: Secure token storage

### Media & UI
- `image_picker`: Camera and gallery access
- `video_player`: Video playback
- `cached_network_image`: Efficient image loading

### Utilities
- `intl`: Internationalization
- `connectivity_plus`: Network connectivity
- `permission_handler`: Device permissions

## 🌍 Multi-language Support

Configured for:
- English (en)
- Kinyarwanda (rw) 
- French (fr)

## 🚧 TODO: Remaining Features

1. **API Integration**: Connect all screens to Django backend
2. **Image/Video Upload**: Implement media handling for case reports
3. **Push Notifications**: Firebase integration
4. **Offline Support**: Local database with sync
5. **Real-time Chat**: WebSocket implementation for community chat
6. **Maps Integration**: Location services for farms/cases

## 🎨 Design System

The Flutter app perfectly matches your React Native design:
- Same color palette and branding
- Consistent spacing and typography
- Material Design components
- Responsive layout for different screen sizes

## 📄 License

MIT License - Same as the original AnimalGuardian project.

---

**AnimalGuardian Flutter** - Modernized livestock management for Rwandan farmers 🐄📱
