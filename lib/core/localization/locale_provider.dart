import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
export 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';

/// Notifier class managing the active application locale.
const Map<String, String> appLanguageNames = {
  'en': 'English',
  'es': 'Spanish',
  'te': 'Telugu',
  'hi': 'Hindi',
  'fr': 'French',
  'ar': 'Arabic',
  'de': 'German',
  'it': 'Italian',
  'ja': 'Japanese',
  'ko': 'Korean',
  'pt': 'Portuguese',
  'zh': 'Chinese',
};

const Map<String, String> _languageNameToCode = {
  'english': 'en',
  'spanish': 'es',
  'telugu': 'te',
  'hindi': 'hi',
  'french': 'fr',
  'arabic': 'ar',
  'german': 'de',
  'italian': 'it',
  'japanese': 'ja',
  'korean': 'ko',
  'portuguese': 'pt',
  'chinese': 'zh',
};

const Set<String> _supportedLanguageCodes = {
  'en',
  'te',
  'hi',
  'es',
  'fr',
  'ar',
  'de',
  'it',
  'ja',
  'ko',
  'pt',
  'zh',
};

String? _normalizeLanguageCode(String? value) {
  final normalized = value?.trim().toLowerCase();
  if (normalized == null || normalized.isEmpty) return null;

  final languageNameCode = _languageNameToCode[normalized];
  if (languageNameCode != null) return languageNameCode;

  final languageCode = normalized.split(RegExp('[-_]')).first;
  return _supportedLanguageCodes.contains(languageCode) ? languageCode : null;
}

class LocaleNotifier extends Notifier<Locale> {
  static const String _localeKey = 'selected_locale';

  @override
  Locale build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedLanguageCode =
        _normalizeLanguageCode(prefs.getString(_localeKey)) ??
            _normalizeLanguageCode(prefs.getString('selected_language'));
    if (savedLanguageCode != null) {
      return Locale(savedLanguageCode);
    }

    final deviceLocales = WidgetsBinding.instance.platformDispatcher.locales;
    for (final deviceLocale in deviceLocales) {
      final deviceLanguageCode =
          _normalizeLanguageCode(deviceLocale.languageCode);
      if (deviceLanguageCode != null) {
        return Locale(deviceLanguageCode);
      }
    }

    return const Locale('en');
  }

  /// Updates and persists the application locale.
  Future<void> setLocale(String languageCode) async {
    final normalizedLanguageCode = _normalizeLanguageCode(languageCode);
    if (normalizedLanguageCode == null) {
      throw ArgumentError.value(languageCode, 'languageCode',
          'The language is not supported by the application.');
    }

    state = Locale(normalizedLanguageCode);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_localeKey, normalizedLanguageCode);

    final languageName = appLanguageNames[normalizedLanguageCode]!;
    await prefs.setString('selected_language', languageName);
  }
}

/// Provider exposing the current app locale.
final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);
