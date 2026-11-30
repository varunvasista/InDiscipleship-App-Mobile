import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:permission_handler/permission_handler.dart';

/// Notifier to handle the dedicated notification permission screen logic.
class NotificationPermissionScreenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setState(bool value) {
    state = value;
  }

  /// Mark that the user has been prompted, so we don't show the screen again.
  Future<void> markAsPrompted() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool('notificationsPrompted', true);
  }

  /// Request permission and update SharedPreferences based on result.
  Future<bool> requestPermission() async {
    final status = await Permission.notification.request();

    if (status.isGranted) {
      await markAsPrompted();
      return true;
    } else {
      // Permission denied or permanently denied
      await markAsPrompted();
      return false;
    }
  }

  /// Decline the permission explicitly.
  Future<void> declinePermission() async {
    await markAsPrompted();
  }
}

/// Provider for the notification permission screen logic.
final notificationPermissionScreenProvider =
    NotifierProvider<NotificationPermissionScreenNotifier, bool>(
  NotificationPermissionScreenNotifier.new,
);
