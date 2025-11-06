class AppConstants {
  static const String appName = 'AnimalGuardian';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Digital Livestock Support System for Smallholder Farmers';
  
  // API Constants
  // Use 10.0.2.2 for Android emulator, localhost for iOS simulator, or your IP for physical device
  static const String baseUrl = 'http://10.0.2.2:8000/api'; // Android emulator
  // static const String baseUrl = 'http://localhost:8000/api'; // iOS simulator
  // static const String baseUrl = 'http://YOUR_COMPUTER_IP:8000/api'; // Physical device
  static const String apiVersion = 'v1';
  
  // Authentication
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';
  
  // Storage Keys
  static const String isFirstLaunchKey = 'is_first_launch';
  static const String languageKey = 'selected_language';
  static const String themeKey = 'selected_theme';
  
  // API Endpoints
  static const String loginEndpoint = '/auth/login/';
  static const String signupEndpoint = '/auth/signup/';
  static const String otpVerifyEndpoint = '/auth/verify-otp/';
  static const String refreshTokenEndpoint = '/auth/refresh/';
  static const String profileEndpoint = '/auth/profile/';
  
  static const String livestockEndpoint = '/livestock/';
  static const String casesEndpoint = '/cases/';
  static const String notificationsEndpoint = '/notifications/';
  static const String communityEndpoint = '/community/';
  static const String marketEndpoint = '/market/';
  static const String weatherEndpoint = '/weather/';
  
  // Pagination
  static const int defaultPageSize = 20;
  
  // Image/Video Constants
  static const int maxImageSizeKB = 5120; // 5MB
  static const int maxVideoSizeMB = 50; // 50MB
  static const List<String> supportedImageFormats = ['jpg', 'jpeg', 'png'];
  static const List<String> supportedVideoFormats = ['mp4', 'mov', 'avi'];
  
  // Validation Constants
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int phoneNumberLength = 10;
  
  // Languages
  static const Map<String, String> supportedLanguages = {
    'en': 'English',
    'rw': 'Kinyarwanda',
    'fr': 'Français',
  };
  
  // Animal Types
  static const List<String> animalTypes = [
    'Cattle',
    'Goat',
    'Sheep',
    'Pig',
    'Chicken',
    'Duck',
    'Turkey',
    'Rabbit',
    'Other',
  ];
  
  // Health Status
  static const List<String> healthStatuses = [
    'Healthy',
    'Sick', 
    'Pregnant',
    'Recovering',
    'Deceased',
  ];
  
  // Case Priority Levels
  static const List<String> casePriorities = [
    'Low',
    'Medium',
    'High',
    'Critical',
  ];
  
  // Case Status
  static const List<String> caseStatuses = [
    'Open',
    'In Progress',
    'Resolved',
    'Closed',
  ];
}
