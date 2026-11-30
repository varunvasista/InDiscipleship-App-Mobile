import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/widgets/app_header.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/features/onboarding/presentation/widgets/onboarding_button.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:indiscipleship/features/notifications/data/notification_repository_impl.dart';
import '../providers/notification_permission_provider.dart';

/// Screen to prompt users to enable notifications after sign up, if they haven't already.
class NotificationPermissionScreen extends ConsumerStatefulWidget {
  final bool isStandalone;
  final String nextRoute;
  const NotificationPermissionScreen({
    super.key,
    this.isStandalone = false,
    this.nextRoute = '/journey-selection',
  });

  @override
  ConsumerState<NotificationPermissionScreen> createState() =>
      _NotificationPermissionScreenState();
}

class _NotificationPermissionScreenState
    extends ConsumerState<NotificationPermissionScreen> {
  bool _isLoading = false;

  Future<void> _handleEnable() async {
    setState(() => _isLoading = true);
    final notifier = ref.read(notificationPermissionScreenProvider.notifier);

    final success = await notifier.requestPermission();

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      // Save to shared preferences
      await ref
          .read(sharedPreferencesProvider)
          .setBool('notifications_enabled', true);

      // Register device token upon successful permission grant
      await ref.read(notificationRepositoryProvider).registerDeviceToken();

      if (!mounted) return;

      if (widget.isStandalone) {
        context.pop();
      } else {
        context.go(widget.nextRoute);
      }
    } else {
      // Show feedback if denied
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.notificationDenied),
        ),
      );
      // We can either stay to let them retry or let them click Maybe Later.
    }
  }

  Future<void> _handleDecline() async {
    final notifier = ref.read(notificationPermissionScreenProvider.notifier);
    await notifier.declinePermission();
    await ref
        .read(sharedPreferencesProvider)
        .setBool('notifications_enabled', false);
    if (!mounted) return;
    if (widget.isStandalone) {
      context.pop();
    } else {
      context.go(widget.nextRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    final messenger = ScaffoldMessenger.of(context);

    if (widget.isStandalone) {
      return Scaffold(
        appBar: AppBar(
          title: Text(localization.notificationsTitle),
          foregroundColor: theme.colorScheme.onSurface,
          elevation: 0,
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Do you like to allow notifications',
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Switch(
                    value: ref
                            .watch(sharedPreferencesProvider)
                            .getBool('notifications_enabled') ??
                        false,
                    activeThumbColor: theme.colorScheme.primary,
                    onChanged: (val) async {
                      if (val) {
                        final notifier = ref.read(
                          notificationPermissionScreenProvider.notifier,
                        );
                        final success = await notifier.requestPermission();
                        if (success) {
                          await ref
                              .read(sharedPreferencesProvider)
                              .setBool('notifications_enabled', true);
                          // Register device token upon successful permission grant
                          await ref
                              .read(notificationRepositoryProvider)
                              .registerDeviceToken();
                        } else {
                          await ref
                              .read(sharedPreferencesProvider)
                              .setBool('notifications_enabled', false);
                          if (mounted) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(localization.notificationDenied),
                              ),
                            );
                          }
                        }
                      } else {
                        await ref
                            .read(sharedPreferencesProvider)
                            .setBool('notifications_enabled', false);
                      }
                      setState(() {});
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            const AppHeader(),

            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Icon or Image
                        Center(
                          child: Container(
                            constraints: const BoxConstraints(
                                maxWidth: 120, maxHeight: 120),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF2C2514)
                                  : const Color(0xFFFEF9E7),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.notifications_active_outlined,
                              size: 60,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Title
                        Text(
                          localization.stayEncouragedDaily,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.manrope(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurface,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Subtitle
                        Text(
                          localization.notificationSubtitle,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.manrope(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 48),

                        // Primary Button
                        SizedBox(
                          height: 56,
                          child: _isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : OnboardingButton(
                                  text: localization.enableNotificationsButton,
                                  fontSize: 16,
                                  onPressed: _handleEnable,
                                ),
                        ),
                        const SizedBox(height: 16),

                        // Secondary Button
                        TextButton(
                          onPressed: _isLoading ? null : _handleDecline,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            localization.maybeLater,
                            style: GoogleFonts.manrope(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Footer Text
                        Text(
                          localization.changeAnytimeSettings,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
