import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// =============================================
/// Sentry Configuration - Error Monitoring
/// =============================================
/// Централизованный мониторинг ошибок в production

class SentryConfig {
  // Sentry DSN - получите на https://sentry.io
  // Для production замените на ваш реальный DSN
  static const String dsn = String.fromEnvironment(
    'SENTRY_DSN',
    defaultValue: '', // Оставьте пустым для локальной разработки
  );

  /// Инициализация Sentry
  static Future<void> init(FutureOr<void> Function() appRunner) async {
    // Не инициализируем Sentry в debug режиме или если DSN пустой
    if (kDebugMode || dsn.isEmpty) {
      await appRunner();
      return;
    }

    await SentryFlutter.init(
      (options) {
        options.dsn = dsn;
        
        // Environment
        options.environment = kReleaseMode ? 'production' : 'development';
        
        // Sample rate для performance (0.0 - 1.0)
        options.tracesSampleRate = 0.2; // 20% транзакций
        
        // Включить профилирование
        options.profilesSampleRate = 0.1; // 10% транзакций
        
        // Автоматический сбор breadcrumbs
        options.enableAutoNativeBreadcrumbs = true;
        options.enableAutoPerformanceTracing = true;
        
        // Настройка для Flutter
        options.attachStacktrace = true;
        options.sendDefaultPii = false; // Не отправлять персональные данные
        
        // Фильтрация событий
        options.beforeSend = (event, {Hint? hint}) {
          // Не отправлять события в debug режиме
          if (kDebugMode) return null;
          
          // Фильтровать некоторые ошибки
          final exception = event.throwable;
          if (exception != null) {
            final message = exception.toString().toLowerCase();
            // Игнорировать сетевые ошибки
            if (message.contains('socketexception') ||
                message.contains('connection refused')) {
              return null;
            }
          }
          
          return event;
        };
      },
      appRunner: appRunner,
    );
  }

  /// Отправить исключение в Sentry
  static Future<void> captureException(
    dynamic exception, {
    dynamic stackTrace,
    String? message,
    Map<String, dynamic>? extra,
  }) async {
    if (kDebugMode) {
      debugPrint('🐛 Exception: $exception');
      debugPrint('📚 Stack: $stackTrace');
      return;
    }

    await Sentry.captureException(
      exception,
      stackTrace: stackTrace,
      hint: Hint.withMap({
        if (message != null) 'message': message,
        if (extra != null) ...extra,
      }),
    );
  }

  /// Отправить сообщение в Sentry
  static Future<void> captureMessage(
    String message, {
    SentryLevel level = SentryLevel.info,
    Map<String, dynamic>? extra,
  }) async {
    if (kDebugMode) {
      debugPrint('📝 Sentry Message [$level]: $message');
      return;
    }

    await Sentry.captureMessage(
      message,
      level: level,
      params: extra?.values.toList(),
    );
  }

  /// Добавить breadcrumb для отслеживания
  static void addBreadcrumb({
    required String message,
    String? category,
    Map<String, dynamic>? data,
    SentryLevel level = SentryLevel.info,
  }) {
    if (kDebugMode) {
      debugPrint('🍞 Breadcrumb [$category]: $message');
      return;
    }

    Sentry.addBreadcrumb(Breadcrumb(
      message: message,
      category: category,
      data: data,
      level: level,
      timestamp: DateTime.now(),
    ));
  }

  /// Установить пользователя для трекинга
  static Future<void> setUser({
    required String id,
    String? email,
    String? username,
    Map<String, String>? extra,
  }) async {
    if (kDebugMode) {
      debugPrint('👤 Set Sentry User: $id ($email)');
      return;
    }

    await Sentry.configureScope((scope) {
      scope.setUser(SentryUser(
        id: id,
        email: email,
        username: username,
        data: extra,
      ));
    });
  }

  /// Очистить данные пользователя (при logout)
  static Future<void> clearUser() async {
    if (kDebugMode) {
      debugPrint('👤 Clear Sentry User');
      return;
    }

    await Sentry.configureScope((scope) {
      scope.setUser(null);
    });
  }

  /// Установить тег для фильтрации
  static Future<void> setTag(String key, String value) async {
    if (kDebugMode) return;

    await Sentry.configureScope((scope) {
      scope.setTag(key, value);
    });
  }

  /// Обернуть функцию с отлавливанием ошибок
  static Future<T?> captureErrors<T>(
    Future<T> Function() operation, {
    String? operationName,
  }) async {
    try {
      return await operation();
    } catch (exception, stackTrace) {
      await captureException(
        exception,
        stackTrace: stackTrace,
        message: operationName,
      );
      rethrow;
    }
  }
}

/// Extension для удобного использования с try-catch
extension SentryExceptionExtension on Object {
  Future<void> reportToSentry({StackTrace? stackTrace}) async {
    await SentryConfig.captureException(this, stackTrace: stackTrace);
  }
}
