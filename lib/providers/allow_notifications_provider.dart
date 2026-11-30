import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';

/// Notifier to manage the notification permission state, persisting to SharedPreferences.
class NotificationPermissionNotifier extends Notifier<bool> {
  static const _key = 'notificationsEnabled';

  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(_key) ?? false;
  }

  /// Toggles the notification state and saves it to SharedPreferences.
  Future<void> toggle(bool value) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_key, value);
    state = value;
  }
}

/// Provider for notification toggle state.
final allowNotificationsProvider =
    NotifierProvider<NotificationPermissionNotifier, bool>(() {
  return NotificationPermissionNotifier();
});
