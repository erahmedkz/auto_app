import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';
import 'auth_provider.dart';

/// Theme mode provider - manages app theme globally
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier(ref);
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final Ref _ref;
  static const String _themeKey = 'app_theme';

  ThemeModeNotifier(this._ref) : super(ThemeMode.dark) {
    _loadTheme();
  }

  /// Load theme from local storage
  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString(_themeKey);
      
      if (savedTheme != null) {
        state = _stringToThemeMode(savedTheme);
      } else {
        // Check user's theme from auth state
        final user = _ref.read(authStateProvider).valueOrNull;
        if (user != null) {
          state = _stringToThemeMode(user.theme);
        }
      }
    } catch (e) {
      debugPrint('Error loading theme: $e');
    }
  }

  /// Set theme and persist to local storage and backend
  Future<void> setTheme(ThemeMode mode) async {
    state = mode;
    
    try {
      // Save to local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, _themeModeToString(mode));
      
      // Sync with backend if user is authenticated
      final apiService = _ref.read(apiServiceProvider);
      if (apiService.isAuthenticated) {
        await apiService.patch('/api/users/me/theme', data: {
          'theme': _themeModeToString(mode),
        });
      }
    } catch (e) {
      debugPrint('Error saving theme: $e');
    }
  }

  /// Toggle between light and dark themes
  void toggleTheme() {
    if (state == ThemeMode.dark) {
      setTheme(ThemeMode.light);
    } else {
      setTheme(ThemeMode.dark);
    }
  }

  /// Sync theme with user data after login
  void syncWithUser(String userTheme) {
    final newMode = _stringToThemeMode(userTheme);
    if (state != newMode) {
      state = newMode;
    }
  }

  ThemeMode _stringToThemeMode(String theme) {
    switch (theme.toLowerCase()) {
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      case 'dark':
      default:
        return ThemeMode.dark;
    }
  }

  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.system:
        return 'system';
      case ThemeMode.dark:
        return 'dark';
    }
  }
}

/// Convenience provider for checking if dark mode is active
final isDarkModeProvider = Provider<bool>((ref) {
  final themeMode = ref.watch(themeModeProvider);
  return themeMode == ThemeMode.dark;
});
