import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'shared_preferences_provider.dart';

// Locale Provider
final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return LocaleNotifier(prefs);
});

class LocaleNotifier extends StateNotifier<Locale> {
  final SharedPreferences _prefs;
  static const String _key = 'locale';

  LocaleNotifier(this._prefs) : super(_loadLocale(_prefs));

  static Locale _loadLocale(SharedPreferences prefs) {
    final localeCode = prefs.getString(_key) ?? 'ru';
    return Locale(localeCode);
  }

  Future<void> setLocale(Locale locale) async {
    await _prefs.setString(_key, locale.languageCode);
    state = locale;
  }

  Future<void> setLanguage(String languageCode) async {
    await setLocale(Locale(languageCode));
  }
}

// Supported Languages Provider
final supportedLanguagesProvider = Provider<List<LanguageModel>>((ref) {
  return [
    LanguageModel(
      code: 'ru',
      name: 'Русский',
      flag: '🇷🇺',
      locale: const Locale('ru'),
    ),
    LanguageModel(
      code: 'kk',
      name: 'Қазақша',
      flag: '🇰🇿',
      locale: const Locale('kk'),
    ),
    LanguageModel(
      code: 'en',
      name: 'English',
      flag: '🇺🇸',
      locale: const Locale('en'),
    ),
  ];
});

// Current Language Provider
final currentLanguageProvider = Provider<LanguageModel>((ref) {
  final locale = ref.watch(localeProvider);
  final languages = ref.watch(supportedLanguagesProvider);
  
  return languages.firstWhere(
    (lang) => lang.locale.languageCode == locale.languageCode,
    orElse: () => languages.first,
  );
});

// Language Model
class LanguageModel {
  final String code;
  final String name;
  final String flag;
  final Locale locale;

  LanguageModel({
    required this.code,
    required this.name,
    required this.flag,
    required this.locale,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LanguageModel && other.code == code;
  }

  @override
  int get hashCode => code.hashCode;
}
