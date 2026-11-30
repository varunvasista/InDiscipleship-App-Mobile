import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/features/notifications/presentation/providers/reminder_providers.dart';
import 'package:indiscipleship/features/notifications/data/notification_repository_impl.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

// Stable notification IDs per reminder type
const int _kPrayerNotificationId = 100;
const int _kLessonNotificationId = 101;

class ReminderSettingsScreen extends ConsumerWidget {
  const ReminderSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final localization = AppLocalizations.of(context)!;

    final effectiveSettings = ref.watch(effectiveReminderSettingsProvider);
    final currentUid = ref.watch(currentUidProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          localization.reminderSettingsTitle,
          style: GoogleFonts.manrope(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildReminderCard(
                context,
                ref: ref,
                uid: currentUid,
                title: localization.prayerReminderTitle,
                subtitle: localization.prayerReminderSubtitle,
                icon: Icons.alarm,
                enabled: effectiveSettings.prayer.enabled,
                useAdminDefault: effectiveSettings.prayer.useAdminDefault,
                timeMinutes: effectiveSettings.prayer.effectiveTimeMinutes,
                type: 'prayer',
                notificationId: _kPrayerNotificationId,
                notificationTitle:
                    effectiveSettings.prayer.title ?? 'Time to Pray',
                notificationBody: effectiveSettings.prayer.message ??
                    'Spend a few minutes with God today.',
                isDark: isDark,
              ),
              const SizedBox(height: 24),
              _buildReminderCard(
                context,
                ref: ref,
                uid: currentUid,
                title: localization.dailyLessonReminderTitle,
                subtitle: localization.dailyLessonReminderSubtitle,
                icon: Icons.menu_book,
                enabled: effectiveSettings.lesson.enabled,
                useAdminDefault: effectiveSettings.lesson.useAdminDefault,
                timeMinutes: effectiveSettings.lesson.effectiveTimeMinutes,
                type: 'lesson',
                notificationId: _kLessonNotificationId,
                notificationTitle: effectiveSettings.lesson.title ??
                    'Today\'s Lesson is Ready',
                notificationBody: effectiveSettings.lesson.message ??
                    'Don\'t forget to complete your lesson today.',
                isDark: isDark,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReminderCard(
    BuildContext context, {
    required WidgetRef ref,
    required String? uid,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool enabled,
    required bool useAdminDefault,
    required int timeMinutes,
    required String type,
    required int notificationId,
    required String notificationTitle,
    required String notificationBody,
    required bool isDark,
  }) {
    final theme = Theme.of(context);
    final repo = ref.read(reminderRepositoryProvider);
    final notifRepo = ref.read(notificationRepositoryProvider);
    final localization = AppLocalizations.of(context)!;

    final timeOfDay = TimeOfDay(
      hour: timeMinutes ~/ 60,
      minute: timeMinutes % 60,
    );

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? theme.colorScheme.surfaceContainerHighest
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 28, color: theme.colorScheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              Switch(
                value: enabled,
                onChanged: uid == null
                    ? null
                    : (val) async {
                        _showSavingSnackbar(context);
                        try {
                          await repo.updateUserReminder(uid, type,
                              enabled: val);
                          if (!val) {
                            await notifRepo.cancelDailyReminder(notificationId);
                          }
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).clearSnackBars();
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).clearSnackBars();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content:
                                    Text('${localization.failedToSave}: $e'),
                                backgroundColor: theme.colorScheme.error,
                              ),
                            );
                          }
                        }
                      },
                activeThumbColor: theme.colorScheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: GoogleFonts.manrope(
              fontSize: 14,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                localization.useAdminDefault,
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              Switch(
                value: useAdminDefault,
                onChanged: (!enabled || uid == null)
                    ? null
                    : (val) async {
                        _showSavingSnackbar(context);
                        try {
                          await repo.updateUserReminder(uid, type,
                              useAdminDefault: val);
                          if (val) {
                            await notifRepo.cancelDailyReminder(notificationId);
                          }
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).clearSnackBars();
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).clearSnackBars();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content:
                                    Text('${localization.failedToSave}: $e'),
                                backgroundColor: theme.colorScheme.error,
                              ),
                            );
                          }
                        }
                      },
                activeThumbColor: theme.colorScheme.primary,
              ),
            ],
          ),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                localization.timeLabel,
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              OutlinedButton(
                onPressed: (!enabled || useAdminDefault || uid == null)
                    ? null
                    : () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: timeOfDay,
                        );
                        if (picked != null && context.mounted) {
                          final pickedMinutes =
                              picked.hour * 60 + picked.minute;
                          // Save chosen time to Firestore
                          await repo.updateUserReminder(uid, type,
                              customTimeMinutes: pickedMinutes);
                          // Schedule device-local daily notification
                          await notifRepo.scheduleDailyReminder(
                            id: notificationId,
                            title: notificationTitle,
                            body: notificationBody,
                            hour: picked.hour,
                            minute: picked.minute,
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).clearSnackBars();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Reminder set for ${picked.format(context)} every day.',
                                  style: GoogleFonts.manrope(
                                      fontWeight: FontWeight.w600),
                                ),
                                backgroundColor: theme.colorScheme.primary,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        }
                      },
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: BorderSide(
                    color: (!enabled || useAdminDefault)
                        ? theme.colorScheme.outlineVariant
                            .withValues(alpha: 0.5)
                        : theme.colorScheme.outlineVariant,
                  ),
                ),
                child: Text(
                  timeOfDay.format(context),
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w600,
                    color: (!enabled || useAdminDefault)
                        ? theme.colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.5)
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          if (enabled && !useAdminDefault) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.phone_android_rounded,
                    size: 14, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  'Reminder scheduled on this device.',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showSavingSnackbar(BuildContext context) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 16),
            Text('Saving preferences...'),
          ],
        ),
        duration: Duration(seconds: 1),
      ),
    );
  }
}
