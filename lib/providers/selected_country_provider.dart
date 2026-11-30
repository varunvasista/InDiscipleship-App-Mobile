import 'dart:ui' as ui;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/core/constants/countries.dart';

final selectedCountryProvider =
    NotifierProvider<SelectedCountryNotifier, String?>(
  SelectedCountryNotifier.new,
);

class SelectedCountryNotifier extends Notifier<String?> {
  @override
  String? build() {
    final countryCode = ui.PlatformDispatcher.instance.locale.countryCode;
    if (countryCode != null && countryCodeToName.containsKey(countryCode)) {
      return countryCodeToName[countryCode];
    }
    return null;
  }

  void setState(String? value) {
    state = value;
  }
}
