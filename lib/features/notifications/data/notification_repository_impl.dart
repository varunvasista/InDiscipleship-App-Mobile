import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:timezone/timezone.dart' as tz;
import 'dart:developer' as developer;
import 'package:indiscipleship/core/services/notification_navigation_service.dart';
import 'notification_repository.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Handle background message if needed
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return NotificationRepositoryImpl(prefs: prefs);
});

class NotificationRepositoryImpl implements NotificationRepository {
  final FirebaseFirestore _firestore;
  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _localNotifications;
  final SharedPreferences _prefs;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.max,
  );

  NotificationRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseMessaging? messaging,
    FlutterLocalNotificationsPlugin? localNotifications,
    required SharedPreferences prefs,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _messaging = messaging ?? FirebaseMessaging.instance,
        _localNotifications =
            localNotifications ?? FlutterLocalNotificationsPlugin(),
        _prefs = prefs;

  String? get _uid {
    final isLoggedIn = _prefs.getBool('is_logged_in') ?? false;
    final username = _prefs.getString('current_username');
    if (isLoggedIn && username != null && username.isNotEmpty) {
      return username.toLowerCase();
    }
    final user = FirebaseAuth.instance.currentUser;
    return user?.uid;
  }

  @override
  Future<void> initializeNotifications() async {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Initialize local notifications for foreground
    const initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettingsDarwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );
    await _localNotifications.initialize(
      settings: initializationSettings,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;

      final data = message.data;
      if (data['type'] == 'chat' || data['type'] == 'family_chat') {
        final familyId = data['familyId'];
        if (familyId != null &&
            NotificationNavigationService.isCurrentRoute(
                '/family-chat/$familyId')) {
          // Suppress push notification if we are already viewing this chat
          return;
        }
      }

      if (notification != null) {
        _localNotifications.show(
          id: notification.hashCode,
          title: notification.title,
          body: notification.body,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              _channel.id,
              _channel.name,
              channelDescription: _channel.description,
              icon: android?.smallIcon ?? '@mipmap/ic_launcher',
              groupKey: data['collapse_key'],
            ),
            iOS: const DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
              threadIdentifier: 'chat',
            ),
          ),
        );
      }
    });

    _messaging.onTokenRefresh.listen((token) {
      refreshDeviceToken(token);
    });

    // Handle background notification tap
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationTap(message);
    });

    // Handle terminated notification tap
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      // Delay slightly to ensure router is ready
      Future.delayed(const Duration(milliseconds: 500), () {
        _handleNotificationTap(initialMessage);
      });
    }

    // Automatically register/update token on startup if logged in and permission is granted
    try {
      final uid = _uid;
      if (uid != null) {
        final settings = await _messaging.getNotificationSettings();
        if (settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional) {
          final token = await _messaging.getToken();
          if (token != null) {
            await _firestore.collection('users').doc(uid).set({
              'fcmTokens': FieldValue.arrayUnion([token]),
            }, SetOptions(merge: true));
          }
        }
      }
    } catch (e, st) {
      developer.log('Error registering token on startup',
          error: e, stackTrace: st);
    }
  }

  void _handleNotificationTap(RemoteMessage message) {
    NotificationNavigationService.handleNotificationMessage(
      message.data,
      message.messageId,
    );
  }

  @override
  Future<void> registerDeviceToken() async {
    try {
      final uid = _uid;
      if (uid == null) return;

      final settings = await _messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        final token = await _messaging.getToken();
        if (token != null) {
          await _firestore.collection('users').doc(uid).set({
            'fcmTokens': FieldValue.arrayUnion([token]),
          }, SetOptions(merge: true));
        }
      }
    } catch (e, st) {
      developer.log('Error registering device token', error: e, stackTrace: st);
    }
  }

  @override
  Future<void> unregisterDeviceToken() async {
    try {
      final uid = _uid;
      if (uid == null) return;

      final token = await _messaging.getToken();
      if (token != null) {
        await _firestore.collection('users').doc(uid).set({
          'fcmTokens': FieldValue.arrayRemove([token]),
        }, SetOptions(merge: true));
      }
      await _messaging.deleteToken();
    } catch (e, st) {
      developer.log('Error unregistering device token',
          error: e, stackTrace: st);
    }
  }

  @override
  Future<void> refreshDeviceToken(String token) async {
    try {
      final uid = _uid;
      if (uid == null) return;

      await _firestore.collection('users').doc(uid).set({
        'fcmTokens': FieldValue.arrayUnion([token]),
      }, SetOptions(merge: true));
    } catch (e, st) {
      developer.log('Error refreshing device token', error: e, stackTrace: st);
    }
  }

  /// Schedules a recurring daily local notification at the given [hour]:[minute].
  /// Uses a unique [id] per reminder type so they can be individually cancelled.
  @override
  Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    try {
      // Cancel any existing notification with this id first
      await _localNotifications.cancel(id: id);

      // Build a TZDateTime for the next occurrence of hour:minute in local tz
      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      // If the time has already passed today, schedule for tomorrow
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      const androidDetails = AndroidNotificationDetails(
        'daily_reminders_channel',
        'Daily Reminders',
        channelDescription:
            'Daily reminder notifications for lessons and prayer.',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _localNotifications.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time, // repeat daily
      );
    } catch (e, st) {
      developer.log('Error scheduling daily reminder',
          error: e, stackTrace: st);
    }
  }

  @override
  Future<void> cancelDailyReminder(int id) async {
    try {
      await _localNotifications.cancel(id: id);
    } catch (e, st) {
      developer.log('Error cancelling daily reminder',
          error: e, stackTrace: st);
    }
  }
}
