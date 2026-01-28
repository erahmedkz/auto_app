import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// SharedPreferences Provider
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences not initialized');
});

// Helper providers for common SharedPreferences operations
final firstLaunchProvider = StateNotifierProvider<FirstLaunchNotifier, bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return FirstLaunchNotifier(prefs);
});

class FirstLaunchNotifier extends StateNotifier<bool> {
  final SharedPreferences _prefs;
  static const String _key = 'first_launch';

  FirstLaunchNotifier(this._prefs) : super(_prefs.getBool(_key) ?? true);

  Future<void> setNotFirstLaunch() async {
    await _prefs.setBool(_key, false);
    state = false;
  }
}

// Search History Provider
final searchHistoryProvider = StateNotifierProvider<SearchHistoryNotifier, List<String>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SearchHistoryNotifier(prefs);
});

class SearchHistoryNotifier extends StateNotifier<List<String>> {
  final SharedPreferences _prefs;
  static const String _key = 'search_history';
  static const int _maxHistoryItems = 10;

  SearchHistoryNotifier(this._prefs) 
      : super(_prefs.getStringList(_key) ?? []);

  Future<void> addSearchQuery(String query) async {
    if (query.trim().isEmpty) return;
    
    final updatedHistory = [...state];
    
    // Remove duplicate if exists
    updatedHistory.remove(query);
    
    // Add to beginning
    updatedHistory.insert(0, query);
    
    // Limit history size
    if (updatedHistory.length > _maxHistoryItems) {
      updatedHistory.removeRange(_maxHistoryItems, updatedHistory.length);
    }
    
    await _prefs.setStringList(_key, updatedHistory);
    state = updatedHistory;
  }

  Future<void> removeSearchQuery(String query) async {
    final updatedHistory = state.where((item) => item != query).toList();
    await _prefs.setStringList(_key, updatedHistory);
    state = updatedHistory;
  }

  Future<void> clearHistory() async {
    await _prefs.remove(_key);
    state = [];
  }
}

// Notifications Preference Provider
final notificationsEnabledProvider = StateNotifierProvider<NotificationsPreferenceNotifier, bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return NotificationsPreferenceNotifier(prefs);
});

class NotificationsPreferenceNotifier extends StateNotifier<bool> {
  final SharedPreferences _prefs;
  static const String _key = 'notifications_enabled';

  NotificationsPreferenceNotifier(this._prefs) 
      : super(_prefs.getBool(_key) ?? true);

  Future<void> setEnabled(bool enabled) async {
    await _prefs.setBool(_key, enabled);
    state = enabled;
  }
}

// Biometrics Preference Provider
final biometricsEnabledProvider = StateNotifierProvider<BiometricsPreferenceNotifier, bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return BiometricsPreferenceNotifier(prefs);
});

class BiometricsPreferenceNotifier extends StateNotifier<bool> {
  final SharedPreferences _prefs;
  static const String _key = 'biometrics_enabled';

  BiometricsPreferenceNotifier(this._prefs) 
      : super(_prefs.getBool(_key) ?? false);

  Future<void> setEnabled(bool enabled) async {
    await _prefs.setBool(_key, enabled);
    state = enabled;
  }
}

// Recent Searches Provider
final recentSearchesProvider = StateNotifierProvider<RecentSearchesNotifier, List<Map<String, dynamic>>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return RecentSearchesNotifier(prefs);
});

class RecentSearchesNotifier
    extends StateNotifier<List<Map<String, dynamic>>> {
  final SharedPreferences _prefs;
  static const String _key = 'recent_searches';

  RecentSearchesNotifier(this._prefs)
      : super(_loadInitialState(_prefs));

  static List<Map<String, dynamic>> _loadInitialState(
    SharedPreferences prefs,
  ) {
    final stored = prefs.getStringList(_key);
    if (stored == null) return [];

    return stored.map((entry) {
      final decoded = jsonDecode(entry);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return <String, dynamic>{};
    }).toList();
  }

  List<String> _encode(List<Map<String, dynamic>> searches) =>
      searches.map(jsonEncode).toList();

  Future<void> addRecentSearch(Map<String, dynamic> searchParams) async {
    final updatedSearches = [...state];
    final encodedTarget = jsonEncode(searchParams);

    updatedSearches.removeWhere(
      (search) => jsonEncode(search) == encodedTarget,
    );

    updatedSearches.insert(0, searchParams);

    if (updatedSearches.length > 5) {
      updatedSearches.removeRange(5, updatedSearches.length);
    }

    state = updatedSearches;
    await _prefs.setStringList(_key, _encode(updatedSearches));
  }

  Future<void> clearRecentSearches() async {
    await _prefs.remove(_key);
    state = [];
  }
}
