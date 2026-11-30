import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../models/notification_model.dart';
import '../../../../features/notifications/presentation/providers/notification_providers.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/repositories/notification_repository.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  String _getRelativeTime(DateTime time, AppLocalizations l10n) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return l10n.justNow;
    if (diff.inHours < 1) return l10n.minAgo(diff.inMinutes);
    if (diff.inDays < 1) {
      if (diff.inHours == 1) return l10n.hourAgo(1);
      return l10n.hoursAgo(diff.inHours);
    }
    if (diff.inDays == 1) return l10n.yesterday;
    return l10n.daysAgo(diff.inDays);
  }

  String _getLocalizedTitle(
      AppLocalizations l10n, NotificationModel notification) {
    if (notification.type == 'mentor_invite') {
      return l10n.notifMentorRequestTitle;
    }

    switch (notification.title) {
      case 'notification_mentor_message':
        return l10n.notifMentorMessageTitle;
      case 'notification_daily_prayer':
        return l10n.notifDailyPrayerTitle;
      case 'notification_community_worship':
        return l10n.notifCommunityWorshipTitle;
      case 'notification_lesson_reminder':
        return l10n.notifLessonReminderTitle;
      case 'notification_community_update':
        return l10n.notifCommunityUpdateTitle;
      default:
        return notification.title;
    }
  }

  String _getLocalizedDesc(
      AppLocalizations l10n, NotificationModel notification) {
    if (notification.type == 'mentor_invite') {
      String desc = notification.message;
      if (desc.contains('requested you to be their mentor.')) {
        desc = desc.replaceAll(
            'requested you to be their mentor.', l10n.requestedToBeMentor);
      } else if (desc.contains('requested you as a mentor for')) {
        desc = desc.replaceAll(
            'requested you as a mentor for', l10n.requestedAsMentorFor);
      }
      return desc;
    }

    switch (notification.title) {
      case 'notification_mentor_message':
        return l10n.notifMentorMessageDesc;
      case 'notification_daily_prayer':
        return l10n.notifDailyPrayerDesc;
      case 'notification_community_worship':
        return l10n.notifCommunityWorshipDesc;
      case 'notification_lesson_reminder':
        return l10n.notifLessonReminderDesc;
      case 'notification_community_update':
        return l10n.notifCommunityUpdateDesc;
      default:
        return notification.message;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final notificationsAsync = ref.watch(notificationsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'In Discipleship',
          style: GoogleFonts.manrope(
            fontWeight: FontWeight.w900,
            fontSize: 20,
            color: theme.colorScheme.onSurface,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: theme.colorScheme.onSurface),
            onSelected: (value) async {
              if (value == 'mark_read') {
                final prefs = ref.read(sharedPreferencesProvider);
                final username = prefs.getString('current_username');
                if (username != null && username.isNotEmpty) {
                  final uid = username.toLowerCase();
                  await ref
                      .read(notificationRepositoryProvider)
                      .markAllAsRead(uid);
                }
              } else if (value == 'clear_all') {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(l10n.clearNotificationsTitle),
                    content: Text(l10n.clearNotificationsDesc),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.cancel),
                      ),
                      TextButton(
                        onPressed: () async {
                          Navigator.of(context).pop();
                          final prefs = ref.read(sharedPreferencesProvider);
                          final username = prefs.getString('current_username');
                          if (username != null && username.isNotEmpty) {
                            final uid = username.toLowerCase();
                            await ref
                                .read(notificationRepositoryProvider)
                                .clearAllNotifications(uid);
                          }
                        },
                        child: Text(l10n.clearBtn,
                            style: const TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) {
              return [
                PopupMenuItem<String>(
                  value: 'mark_read',
                  child: Text(l10n.markAllAsRead),
                ),
                PopupMenuItem<String>(
                  value: 'clear_all',
                  child: Text(l10n.clearAllNotifications),
                ),
              ];
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: constraints.maxWidth > 600
                    ? constraints.maxWidth * 0.1
                    : 24.0,
                vertical: 24.0,
              ),
              child: notificationsAsync.when(
                data: (notifications) {
                  if (notifications.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 100.0),
                        child: Text(
                          l10n.noNotifications,
                          style: GoogleFonts.manrope(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }

                  final now = DateTime.now();
                  final today = DateTime(now.year, now.month, now.day);
                  final weekAgo = today.subtract(const Duration(days: 7));

                  final todayNotifications = notifications.where((n) {
                    return n.createdAt.year == now.year &&
                        n.createdAt.month == now.month &&
                        n.createdAt.day == now.day;
                  }).toList();

                  final earlierThisWeekNotifications = notifications.where((n) {
                    final date = DateTime(
                        n.createdAt.year, n.createdAt.month, n.createdAt.day);
                    return date.isBefore(today) &&
                        date.isAfter(weekAgo.subtract(const Duration(days: 1)));
                  }).toList();

                  final olderNotifications = notifications.where((n) {
                    final date = DateTime(
                        n.createdAt.year, n.createdAt.month, n.createdAt.day);
                    return date.isBefore(weekAgo);
                  }).toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              l10n.notificationsTitle,
                              style: GoogleFonts.manrope(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              final notifications =
                                  ref.read(notificationsStreamProvider).value;
                              if (notifications != null) {
                                final unreadIds = notifications
                                    .where((n) => !n.isRead)
                                    .map((n) => n.id)
                                    .toList();
                                if (unreadIds.isNotEmpty) {
                                  ref
                                      .read(localReadNotificationsProvider
                                          .notifier)
                                      .markAllAsRead(unreadIds);
                                }
                              }
                            },
                            child: Text(
                              l10n.notificationsMarkAllRead.toUpperCase(),
                              style: GoogleFonts.manrope(
                                color: const Color(0xFFEAB308),
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      if (todayNotifications.isNotEmpty) ...[
                        _buildSectionHeader(
                            l10n.notificationsToday.toUpperCase(), theme),
                        ...todayNotifications.map((n) => _buildNotificationCard(
                            context, n, l10n, ref, theme)),
                        const SizedBox(height: 24),
                      ],
                      if (earlierThisWeekNotifications.isNotEmpty) ...[
                        _buildSectionHeader(
                            l10n.notificationsEarlierThisWeek.toUpperCase(),
                            theme),
                        ...earlierThisWeekNotifications.map((n) =>
                            _buildNotificationCard(
                                context, n, l10n, ref, theme)),
                        const SizedBox(height: 24),
                      ],
                      if (olderNotifications.isNotEmpty) ...[
                        _buildSectionHeader(
                            l10n.notificationsOlder.toUpperCase(), theme),
                        ...olderNotifications.map((n) => _buildNotificationCard(
                            context, n, l10n, ref, theme)),
                      ],
                    ],
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 100.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, stack) => Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 100.0),
                    child: Text(l10n.errorLoadingNotifications),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: GoogleFonts.manrope(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurfaceVariant,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    NotificationModel notification,
    AppLocalizations l10n,
    WidgetRef ref,
    ThemeData theme,
  ) {
    IconData getIconForType(String type) {
      switch (type) {
        case 'mentor_invite':
        case 'mentor':
          return Icons.person;
        case 'prayer':
          return Icons.favorite;
        case 'event':
          return Icons.calendar_today_outlined;
        case 'lesson':
          return Icons.menu_book;
        case 'family_changed':
          return Icons.people_alt;
        case 'update':
        default:
          return Icons.people_alt;
      }
    }

    final isRead = notification.isRead;
    final amberColor = const Color(0xFFF1B436); // Match Figma amber closely

    final iconBgColor = isRead
        ? theme.colorScheme.surfaceContainerHighest
        : theme.colorScheme.primary.withValues(alpha: 0.1);
    final iconColor = isRead ? theme.colorScheme.onSurfaceVariant : amberColor;

    return GestureDetector(
      onTap: () {
        if (!notification.isRead) {
          ref
              .read(localReadNotificationsProvider.notifier)
              .markAsRead(notification.id);
        }
        if (notification.type == 'mentor_invite') {
          context.push('/mentor-invites');
        } else if (notification.type == 'family_changed') {
          context.go('/community');
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        decoration: BoxDecoration(
          color: theme.cardTheme.color ?? theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border(
            left: BorderSide(
              color: isRead ? Colors.transparent : amberColor,
              width: 5,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  getIconForType(notification.type),
                  color: iconColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _getLocalizedTitle(l10n, notification),
                            style: GoogleFonts.manrope(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              _getRelativeTime(notification.createdAt, l10n),
                              style: GoogleFonts.manrope(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.onSurfaceVariant,
                                letterSpacing: 0.5,
                              ),
                            ),
                            if (!isRead) ...[
                              const SizedBox(width: 8),
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: amberColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _getLocalizedDesc(l10n, notification),
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
