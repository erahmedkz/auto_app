class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Auto Marketplace';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';

  // API & Backend
  static const String baseUrl = 'https://api.automarketplace.com';
  static const int apiTimeout = 30000; // milliseconds
  static const int maxRetryAttempts = 3;

  // Database Tables (Supabase)
  static const String usersCollection = 'users';
  static const String carsCollection = 'cars';
  static const String chatsCollection = 'chats';
  static const String messagesCollection = 'messages';
  static const String favoritesCollection = 'favorites';
  static const String reviewsCollection = 'reviews';
  static const String notificationsCollection = 'notifications';
  static const String brandsCollection = 'brands';
  static const String modelsCollection = 'models';
  static const String reportsCollection = 'reports';

  // Storage Buckets
  static const String carImagesBucket = 'car_images';
  static const String profileImagesBucket = 'profile_images';
  static const String chatImagesBucket = 'chat_images';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Image Upload
  static const int maxImageSizeInMB = 5;
  static const int maxImagesPerCar = 10;
  static const int imageQuality = 85;
  static const int thumbnailSize = 200;

  // Cache
  static const Duration cacheExpiration = Duration(hours: 24);
  static const String cacheKeyPrefix = 'auto_marketplace_cache_';

  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 32;
  static const int phoneNumberLength = 10;
  static const int vinCodeLength = 17;
  
  // Price Range
  static const double minCarPrice = 0;
  static const double maxCarPrice = 10000000;
  
  // Year Range
  static const int minCarYear = 1900;
  static const int currentYear = 2024;
  
  // Mileage Range
  static const int minMileage = 0;
  static const int maxMileage = 1000000;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);

  // Shared Preferences Keys
  static const String prefKeyThemeMode = 'theme_mode';
  static const String prefKeyLocale = 'locale';
  static const String prefKeyFirstLaunch = 'first_launch';
  static const String prefKeyUserId = 'user_id';
  static const String prefKeyAuthToken = 'auth_token';
  static const String prefKeySearchHistory = 'search_history';
  static const String prefKeyNotificationsEnabled = 'notifications_enabled';
  static const String prefKeyBiometricsEnabled = 'biometrics_enabled';

  // Error Messages
  static const String networkErrorMessage = 'Проверьте подключение к интернету';
  static const String serverErrorMessage = 'Ошибка сервера. Попробуйте позже';
  static const String unknownErrorMessage = 'Произошла неизвестная ошибка';
  static const String sessionExpiredMessage = 'Сессия истекла. Войдите снова';
  
  // Success Messages
  static const String carAddedSuccess = 'Объявление успешно добавлено';
  static const String carUpdatedSuccess = 'Объявление успешно обновлено';
  static const String carDeletedSuccess = 'Объявление успешно удалено';
  static const String profileUpdatedSuccess = 'Профиль успешно обновлен';
  
  // Regular Expressions
  static const String emailRegex = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
  static const String phoneRegex = r'^\+?[1-9]\d{9,14}$';
  static const String vinRegex = r'^[A-HJ-NPR-Z0-9]{17}$';
  
  // Map Settings
  static const double defaultMapZoom = 12.0;
  static const double minMapZoom = 5.0;
  static const double maxMapZoom = 20.0;
  static const String mapStylePath = 'assets/map_style.json';
  
  // Social Links
  static const String instagramUrl = 'https://instagram.com/automarketplace';
  static const String facebookUrl = 'https://facebook.com/automarketplace';
  static const String telegramUrl = 'https://t.me/automarketplace';
  static const String whatsappUrl = 'https://wa.me/';
  static const String supportEmail = 'support@automarketplace.com';
  static const String privacyPolicyUrl = 'https://automarketplace.com/privacy';
  static const String termsOfServiceUrl = 'https://automarketplace.com/terms';
}
