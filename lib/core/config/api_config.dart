/// API Configuration - Конфигурация нашего API
/// =============================================
/// Операция "НЕЗАВИСИМОСТЬ" - Свой Backend
/// =============================================

class ApiConfig {
  ApiConfig._();

  /// Base URL для API (передаётся через --dart-define или используется дефолт)
  static const String _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3002',
  );

  /// Получить базовый URL API
  static String get baseUrl => _baseUrl;

  /// API endpoints
  static String get authEndpoint => '$baseUrl/api/auth';
  static String get carsEndpoint => '$baseUrl/api/cars';
  static String get favoritesEndpoint => '$baseUrl/api/favorites';
  static String get chatsEndpoint => '$baseUrl/api/chats';
  static String get usersEndpoint => '$baseUrl/api/users';

  /// Проверка конфигурации
  static bool get isConfigured => _baseUrl.isNotEmpty;

  /// Timeout settings
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
