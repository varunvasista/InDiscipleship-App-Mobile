import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/notifications/data/models/reminder_settings_model.dart';
import 'package:indiscipleship/features/notifications/data/repositories/reminder_repository.dart';
import 'package:indiscipleship/core/services/reminder_scheduler_service.dart';
import 'package:indiscipleship/core/navigation/app_router.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  return ReminderRepositoryImpl();
});

final currentUidProvider = Provider<String?>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final username = prefs.getString('current_username');
  return username?.toLowerCase();
});

final adminReminderDefaultsProvider =
    StreamProvider<ReminderSettingsModel?>((ref) {
  final repo = ref.watch(reminderRepositoryProvider);
  return repo.watchAdminReminderDefaults();
});

final userReminderSettingsProvider =
    StreamProvider<ReminderSettingsModel?>((ref) {
  final repo = ref.watch(reminderRepositoryProvider);
  final uid = ref.watch(currentUidProvider);
  if (uid == null) {
    return Stream.value(null);
  }
  return repo.watchUserReminderSettings(uid);
});

class EffectiveReminderSettings {
  final ReminderConfig prayer;
  final ReminderConfig lesson;

  EffectiveReminderSettings({required this.prayer, required this.lesson});
}

final effectiveReminderSettingsProvider =
    Provider<EffectiveReminderSettings>((ref) {
  final userSettings = ref.watch(userReminderSettingsProvider).value;
  final adminSettings = ref.watch(adminReminderDefaultsProvider).value;

  final userPrayer = userSettings?.prayer;
  final adminPrayer = adminSettings?.prayer;

  final userLesson = userSettings?.lesson;
  final adminLesson = adminSettings?.lesson;

  // Combine user settings with admin defaults
  final effectivePrayer = ReminderConfig(
    enabled: userPrayer?.enabled ?? adminPrayer?.enabled ?? true,
    useAdminDefault: userPrayer?.useAdminDefault ?? true,
    customTimeMinutes: userPrayer?.customTimeMinutes,
    defaultTimeMinutes:
        adminPrayer?.defaultTimeMinutes ?? 420, // default 7:00 AM
    title: adminPrayer?.title,
    message: adminPrayer?.message,
  );

  final effectiveLesson = ReminderConfig(
    enabled: userLesson?.enabled ?? adminLesson?.enabled ?? true,
    useAdminDefault: userLesson?.useAdminDefault ?? true,
    customTimeMinutes: userLesson?.customTimeMinutes,
    defaultTimeMinutes:
        adminLesson?.defaultTimeMinutes ?? 1200, // default 8:00 PM
    title: adminLesson?.title,
    message: adminLesson?.message,
  );

  return EffectiveReminderSettings(
    prayer: effectivePrayer,
    lesson: effectiveLesson,
  );
});

final reminderSchedulerServiceProvider =
    Provider<ReminderSchedulerService>((ref) {
  final service = ReminderSchedulerService(
    onNotificationTap: (payload) {
      if (payload != null && payload.isNotEmpty) {
        if (payload == '/prayer') {
          // Both dashboards handle prayer/general landing
          appRouter.go('/');
        } else if (payload == '/lesson') {
          // Route based on journey type
          final profile = ref.read(userProfileStreamProvider).value;
          final isWithMentor = profile?.journeyType == 'with_mentor';

          if (isWithMentor) {
            appRouter.go('/today');
          } else {
            appRouter.go('/wm-today');
          }
        } else {
          appRouter.go(payload);
        }
      }
    },
  );
  return service;
});

final reminderInitializationProvider = Provider<void>((ref) {
  final scheduler = ref.watch(reminderSchedulerServiceProvider);

  // Listen to authentication changes
  ref.listen<String?>(
    currentUidProvider,
    (previous, next) {
      if (next == null) {
        scheduler.cancelAllReminders();
      }
    },
    fireImmediately: true,
  );

  // Listen to reminder setting changes and sync them
  ref.listen<EffectiveReminderSettings>(
    effectiveReminderSettingsProvider,
    (previous, next) {
      final uid = ref.read(currentUidProvider);
      if (uid != null) {
        scheduler.requestPermissions();
        scheduler.syncSettings(next);
      }
    },
    fireImmediately: true,
  );
});
