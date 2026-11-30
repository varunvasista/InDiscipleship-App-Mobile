import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:developer' as developer;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/foundation.dart';
import 'package:indiscipleship/features/notifications/presentation/providers/reminder_providers.dart';

class ReminderSchedulerService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const int prayerNotificationId = 1001;
  static const int lessonNotificationId = 1002;

  final void Function(String?) onNotificationTap;

  ReminderSchedulerService({required this.onNotificationTap});

  Future<void> initialize() async {
    const initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final initializationSettingsDarwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    final initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    try {
      await _notificationsPlugin.initialize(
        settings: initializationSettings,
        onDidReceiveNotificationResponse: (details) {
          if (details.payload != null) {
            onNotificationTap(details.payload);
          }
        },
      );

      try {
        tz.local.name;
      } catch (e, st) {
        developer.log('ERROR - Local timezone not set',
            error: e, stackTrace: st);
      }
    } catch (e, st) {
      developer.log('ERROR - Initialization failed', error: e, stackTrace: st);
    }
  }

  Future<void> requestPermissions() async {
    try {
      if (Platform.isAndroid) {
        final androidImplementation =
            _notificationsPlugin.resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();

        if (androidImplementation != null) {
          await androidImplementation.requestNotificationsPermission();

          // Request Exact Alarms permission (takes user to Alarms & Reminders settings on Android 12+)
          try {
            await androidImplementation.requestExactAlarmsPermission();
          } catch (e) {
            // Expected to fail on older devices or if denied
          }
        }
      } else if (Platform.isIOS) {
        final iosImplementation =
            _notificationsPlugin.resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>();

        if (iosImplementation != null) {
          await iosImplementation.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
        }
      }
    } catch (e, st) {
      developer.log('Failed to request permissions', error: e, stackTrace: st);
    }
  }

  Future<void> verifyAndHeal(EffectiveReminderSettings settings) async {
    try {
      final pending = await _notificationsPlugin.pendingNotificationRequests();
      bool needsHealing = false;

      if (settings.prayer.enabled &&
          !pending.any((p) => p.id == prayerNotificationId)) {
        needsHealing = true;
      }

      if (settings.lesson.enabled &&
          !pending.any((p) => p.id == lessonNotificationId)) {
        needsHealing = true;
      }

      if (needsHealing) {
        await syncSettings(settings);
      }
    } catch (e, st) {
      developer.log('Failed during verifyAndHeal', error: e, stackTrace: st);
    }
  }

  Future<void> syncSettings(EffectiveReminderSettings settings) async {
    // Process Prayer Reminder
    try {
      await _notificationsPlugin.cancel(id: prayerNotificationId);
    } catch (e, st) {
      developer.log('Failed to cancel Prayer reminder',
          error: e, stackTrace: st);
    }

    if (settings.prayer.enabled) {
      final timeMinutes = settings.prayer.effectiveTimeMinutes;

      await _scheduleDailyReminder(
        id: prayerNotificationId,
        channelId: 'prayer_reminders',
        channelName: 'Prayer Reminders',
        description: 'Daily prayer reminder notifications',
        title: settings.prayer.title ?? 'Time to Pray 🙏',
        message:
            settings.prayer.message ?? 'Spend a few minutes with God today.',
        timeMinutes: timeMinutes,
        payload: '/prayer',
      );
    }

    // Process Lesson Reminder
    try {
      await _notificationsPlugin.cancel(id: lessonNotificationId);
    } catch (e, st) {
      developer.log('Failed to cancel Lesson reminder',
          error: e, stackTrace: st);
    }

    if (settings.lesson.enabled) {
      final timeMinutes = settings.lesson.effectiveTimeMinutes;

      await _scheduleDailyReminder(
        id: lessonNotificationId,
        channelId: 'lesson_reminders',
        channelName: 'Daily Lesson Reminders',
        description: 'Daily discipleship lesson reminders',
        title: settings.lesson.title ?? 'Today\'s Lesson is Ready 📖',
        message: settings.lesson.message ??
            'Continue your discipleship journey today.',
        timeMinutes: timeMinutes,
        payload: '/lesson',
      );
    }

    await logPendingNotifications();
  }

  Future<void> cancelAllReminders() async {
    try {
      await _notificationsPlugin.cancel(id: prayerNotificationId);
      await _notificationsPlugin.cancel(id: lessonNotificationId);
      await logPendingNotifications();
    } catch (e, st) {
      developer.log('Failed to cancel all reminders', error: e, stackTrace: st);
    }
  }

  Future<void> _scheduleDailyReminder({
    required int id,
    required String channelId,
    required String channelName,
    required String description,
    required String title,
    required String message,
    required int timeMinutes,
    required String payload,
  }) async {
    if (kIsWeb) {
      developer.log(
          'INFO - Local notifications scheduling is not supported on the web.');
      return;
    }

    if (timeMinutes < 0 || timeMinutes > 1439) {
      developer
          .log('ERROR - Invalid timeMinutes ($timeMinutes) for $channelName.');
      return;
    }

    final hour = timeMinutes ~/ 60;
    final minute = timeMinutes % 60;

    try {
      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate =
          tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      final androidDetails = AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: description,
        importance: Importance.max,
        priority: Priority.high,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final platformDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: message,
        scheduledDate: scheduledDate,
        notificationDetails: platformDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: payload,
      );
    } catch (e, st) {
      developer.log('ERROR - Failed to schedule reminder $id',
          error: e, stackTrace: st);
    }
  }

  Future<void> logPendingNotifications() async {
    // Left empty as logging pending notifications is a development tool
  }
}
