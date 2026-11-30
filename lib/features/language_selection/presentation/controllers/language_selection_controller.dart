import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/core/localization/locale_provider.dart';

/// Notifier class managing the state of selected language.
/// Defaults to the active persistent language and propagates selection changes.
class LanguageSelectionNotifier extends Notifier<String> {
  static const Map<String, String> _languageToCode = {
    'English': 'en',
    'Telugu': 'te',
    'Hindi': 'hi',
    'Spanish': 'es',
    'French': 'fr',
    'Portuguese': 'pt',
    'German': 'de',
    'Italian': 'it',
    'Korean': 'ko',
    'Japanese': 'ja',
    'Chinese': 'zh',
    'Arabic': 'ar',
  };

  static const Map<String, String> _codeToLanguage = {
    'en': 'English',
    'te': 'Telugu',
    'hi': 'Hindi',
    'es': 'Spanish',
    'fr': 'French',
    'pt': 'Portuguese',
    'de': 'German',
    'it': 'Italian',
    'ko': 'Korean',
    'ja': 'Japanese',
    'zh': 'Chinese',
    'ar': 'Arabic',
  };

  @override
  String build() {
    // React to changes in localeProvider
    final locale = ref.watch(localeProvider);
    return _codeToLanguage[locale.languageCode] ?? 'English';
  }

  /// Updates the selected language and persists it immediately.
  Future<void> changeLanguage(String newLanguage) async {
    final code = _languageToCode[newLanguage] ?? 'en';
    await ref.read(localeProvider.notifier).setLocale(code);
  }
}

/// Provider exposing the selected language state and state modifiers.
final languageSelectionProvider =
    NotifierProvider<LanguageSelectionNotifier, String>(
  LanguageSelectionNotifier.new,
);
