import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/providers/theme_mode_provider.dart';
import 'package:indiscipleship/core/navigation/app_router.dart';
import 'package:indiscipleship/core/theme/app_theme.dart';
import 'package:indiscipleship/core/localization/locale_provider.dart';
import 'package:indiscipleship/firebase_options.dart';
import 'package:indiscipleship/repositories/user_repository.dart';
import 'package:indiscipleship/features/notifications/data/notification_repository_impl.dart';
import 'package:indiscipleship/features/notifications/presentation/providers/reminder_providers.dart';
// import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize timezone database for local notification scheduling
  tzdata.initializeTimeZones();
  final timezoneInfo = await FlutterTimezone.getLocalTimezone();
  tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

  // Shared Preferences
  final sharedPrefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(sharedPrefs)],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  DateTime? _lastAppOpen;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _updateAppOpen();

    // Initialize notifications
    Future.microtask(() async {
      ref.read(notificationRepositoryProvider).initializeNotifications();
      await ref.read(reminderSchedulerServiceProvider).initialize();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _updateAppOpen();
      ref.read(userRepositoryProvider).updateOnlineStatus(true);
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      ref.read(userRepositoryProvider).updateOnlineStatus(false);
    }
  }

  void _updateAppOpen() {
    final now = DateTime.now();
    if (_lastAppOpen == null || now.difference(_lastAppOpen!).inMinutes >= 5) {
      _lastAppOpen = now;
      ref.read(userRepositoryProvider).updateLastAppOpenAt();

      // Self-healing check for reminders on app launch/resume
      Future.microtask(() {
        final scheduler = ref.read(reminderSchedulerServiceProvider);
        final effectiveSettings = ref.read(effectiveReminderSettingsProvider);
        scheduler.verifyAndHeal(effectiveSettings);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Keep the reminderInitializationProvider alive and listening
    ref.listen(reminderInitializationProvider, (_, __) {});

    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: 'In Discipleship',
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return child!;
      },
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ref.watch(themeModeProvider),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: appRouter,
    );
  }
}
