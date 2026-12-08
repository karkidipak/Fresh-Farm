import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_translations.dart';

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('en', '')) {
    _loadSavedLocale();
  }

  void _loadSavedLocale() async {
    // Default to English ('en')
    state = const Locale('en', '');
  }

  void setLanguage(String languageCode) {
    if (AppTranslations.supportedLanguages.any((lang) => lang.code == languageCode)) {
      state = Locale(languageCode, '');
    }
  }

  AppLanguage get currentAppLanguage {
    return AppTranslations.supportedLanguages.firstWhere(
      (lang) => lang.code == state.languageCode,
      orElse: () => AppTranslations.supportedLanguages.first,
    );
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier();
});

final trProvider = Provider.family<String, String>((ref, key) {
  final locale = ref.watch(localeProvider);
  return AppTranslations.get(locale.languageCode, key);
});
