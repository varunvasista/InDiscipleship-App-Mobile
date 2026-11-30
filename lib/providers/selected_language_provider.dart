// Provider for selected language (UI state)
import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedLanguageProvider =
    NotifierProvider<SelectedLanguageNotifier, String>(
  SelectedLanguageNotifier.new,
);

class SelectedLanguageNotifier extends Notifier<String> {
  @override
  String build() => 'English';

  void setState(String value) {
    state = value;
  }
}
