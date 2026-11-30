import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/core/localization/locale_provider.dart';
import 'package:indiscipleship/features/language_selection/presentation/controllers/language_selection_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  test('detects Hindi from the device preferred locales', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final originalLocales = binding.platformDispatcher.locales;
    binding.platformDispatcher.localesTestValue = const [Locale('hi', 'IN')];
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
    );
    addTearDown(() {
      container.dispose();
      binding.platformDispatcher.localesTestValue = originalLocales;
    });

    expect(container.read(localeProvider), const Locale('hi'));
    expect(container.read(languageSelectionProvider), 'Hindi');
  });

  test('restores a saved locale and updates the sign-in language selection',
      () async {
    SharedPreferences.setMockInitialValues({
      'selected_locale': 'hi-IN',
      'selected_language': 'Hindi',
    });
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(localeProvider), const Locale('hi'));
    expect(container.read(languageSelectionProvider), 'Hindi');

    await container
        .read(languageSelectionProvider.notifier)
        .changeLanguage('French');

    expect(container.read(localeProvider), const Locale('fr'));
    expect(container.read(languageSelectionProvider), 'French');
    expect(preferences.getString('selected_locale'), 'fr');
    expect(preferences.getString('selected_language'), 'French');
  });
}
