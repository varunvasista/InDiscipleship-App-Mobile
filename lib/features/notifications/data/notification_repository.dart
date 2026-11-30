abstract class NotificationRepository {
  Future<void> initializeNotifications();
  Future<void> registerDeviceToken();
  Future<void> unregisterDeviceToken();
  Future<void> refreshDeviceToken(String token);
  Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  });
  Future<void> cancelDailyReminder(int id);
}
