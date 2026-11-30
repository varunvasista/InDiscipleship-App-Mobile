import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/models/notification_model.dart';
import 'package:indiscipleship/repositories/notification_repository.dart';

import 'package:indiscipleship/providers/shared_preferences_provider.dart';

final localReadNotificationsProvider =
    NotifierProvider<LocalReadNotificationsNotifier, Set<String>>(
  LocalReadNotificationsNotifier.new,
);

class LocalReadNotificationsNotifier extends Notifier<Set<String>> {
  static const _key = 'read_notifications';

  @override
  Set<String> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final list = prefs.getStringList(_key) ?? [];
    return list.toSet();
  }

  void markAsRead(String id) {
    state = {...state, id};
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setStringList(_key, state.toList());
  }

  void markAllAsRead(List<String> ids) {
    state = {...state, ...ids};
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setStringList(_key, state.toList());
  }
}

final _rawNotificationsStreamProvider =
    StreamProvider<List<NotificationModel>>((ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  final uid = prefs.getString('current_username');

  if (uid == null || uid.isEmpty) {
    return Stream.value([]);
  }

  return repo.streamNotifications(uid);
});

final notificationsStreamProvider =
    Provider<AsyncValue<List<NotificationModel>>>((ref) {
  final rawAsync = ref.watch(_rawNotificationsStreamProvider);
  final readSet = ref.watch(localReadNotificationsProvider);

  return rawAsync.whenData((notifications) {
    return notifications.map((n) {
      if (readSet.contains(n.id)) {
        return n.copyWith(isRead: true);
      }
      return n;
    }).toList();
  });
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final notificationsAsync = ref.watch(notificationsStreamProvider);
  final notifications = notificationsAsync.value ?? [];
  return notifications.where((n) => !n.isRead).length;
});
