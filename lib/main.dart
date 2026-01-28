import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/api_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/localization/app_localizations.dart';
import 'core/providers/shared_preferences_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/providers/locale_provider.dart';
import 'core/services/sentry_config.dart';

/// =============================================
/// Auto Marketplace - Main Application
/// =============================================
/// Операция "НЕЗАВИСИМОСТЬ" - PostgreSQL Backend
/// Supabase удалён. Используем свой API.
/// С интеграцией Sentry для мониторинга ошибок.
/// =============================================

void main() async {
  // Инициализация Sentry с обработкой ошибок
  await SentryConfig.init(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // System UI customization
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    // Set preferred orientations
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Log API configuration
    if (ApiConfig.isConfigured) {
      debugPrint('✅ API сконфигурирован: ${ApiConfig.baseUrl}');
    } else {
      debugPrint('⚠️ Используется дефолтный API URL: ${ApiConfig.baseUrl}');
      debugPrint('💡 Для production передайте --dart-define=API_BASE_URL=https://your-api.com');
    }

    // Initialize SharedPreferences
    final sharedPreferences = await SharedPreferences.getInstance();

    runApp(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        ],
        child: const AutoMarketplaceApp(),
      ),
    );
  });
}

class AutoMarketplaceApp extends ConsumerWidget {
  const AutoMarketplaceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,

      // Theme
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,

      // Localization
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Navigation
      routerConfig: router,

      // Builder for responsive text scaling
      builder: (context, child) {
        final mediaQueryData = MediaQuery.of(context);
        final clampedScaler = mediaQueryData.textScaler.clamp(
          minScaleFactor: 0.8,
          maxScaleFactor: 1.2,
        );

        return MediaQuery(
          data: mediaQueryData.copyWith(textScaler: clampedScaler),
          child: child!,
        );
      },
    );
  }
}
