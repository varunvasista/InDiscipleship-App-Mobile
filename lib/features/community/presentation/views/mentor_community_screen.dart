import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../common/widgets/app_bottom_navigation.dart';
import '../../../dashboard/presentation/widgets/app_drawer.dart';
import '../../../mentor/presentation/widgets/mentor_dashboard_header.dart';
import '../../data/models/family_chat_model.dart';
import '../../data/models/special_session_request_model.dart';
import '../../data/repositories/family_chat_repository.dart';
import '../../providers/family_chat_providers.dart';
import '../../providers/special_session_providers.dart';
import 'family_chat_screen.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

class MentorCommunityScreen extends StatelessWidget {
  const MentorCommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final currentRoute = GoRouterState.of(context).uri.path;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: const MentorDashboardHeader(showDrawer: true),
        drawer: AppDrawer(currentRoute: currentRoute),
        bottomNavigationBar: const AppBottomNavigation(currentIndex: 3),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.community,
                      style: GoogleFonts.inter(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.yourElijahFamilies,
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const TabBar(
                tabs: [
                  Tab(text: 'Chat'),
                  Tab(text: 'Requests'),
                  Tab(text: 'Archive'),
                ],
              ),
              const Expanded(
                child: TabBarView(
                  children: [
                    _MentorFamilyChatList(archived: false),
                    _MentorRequestsList(),
                    _MentorFamilyChatList(archived: true),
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

class _MentorFamilyChatList extends ConsumerWidget {
  final bool archived;

  const _MentorFamilyChatList({required this.archived});

  Future<void> _toggleArchive(
    BuildContext context,
    WidgetRef ref,
    FamilyChatModel chat,
  ) async {
    try {
      await ref.read(familyChatRepositoryProvider).setFamilyArchived(
            familyId: chat.familyId,
            isArchived: !chat.isArchived,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              chat.isArchived ? 'Family unarchived.' : 'Family archived.',
            ),
          ),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update archive: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final familyChatsAsync = ref.watch(mentorFamilyChatsProvider);

    return familyChatsAsync.when(
      data: (allChats) {
        final chats =
            allChats.where((chat) => chat.isArchived == archived).toList();
        if (chats.isEmpty) {
          return Center(
            child: Text(
              archived ? 'No archived families.' : l10n.noElijahFamiliesYet,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          );
        }

        return ListView.builder(
          itemCount: chats.length,
          itemBuilder: (context, index) {
            final chat = chats[index];
            return ListTile(
              key: ValueKey(chat.familyId),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              leading: CircleAvatar(
                backgroundColor:
                    theme.colorScheme.primary.withValues(alpha: 0.1),
                radius: 28,
                child: Text(
                  chat.familyName.isNotEmpty
                      ? chat.familyName[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              title: Text(
                chat.familyName,
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Text(
                chat.lastMessage ?? l10n.noMessagesYet,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
              trailing: chat.lastMessageAt != null
                  ? Text(
                      _formatTimestamp(chat.lastMessageAt!, l10n),
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    )
                  : null,
              onLongPress: () => _toggleArchive(context, ref, chat),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FamilyChatScreen(
                      familyId: chat.familyId,
                      familyName: chat.familyName,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}

class _MentorRequestsList extends ConsumerWidget {
  const _MentorRequestsList();

  Future<DateTime?> _chooseSchedule(BuildContext context) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
    );
    if (date == null || !context.mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _schedule(
    BuildContext context,
    WidgetRef ref,
    SpecialSessionRequestModel request,
  ) async {
    final scheduledAt = await _chooseSchedule(context);
    if (scheduledAt == null) return;
    try {
      await ref.read(specialSessionRepositoryProvider).scheduleRequest(
            request: request,
            scheduledAt: scheduledAt,
          );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not schedule session: $error')),
        );
      }
    }
  }

  Future<void> _start(
    BuildContext context,
    WidgetRef ref,
    SpecialSessionRequestModel request,
  ) async {
    try {
      if (request.status == SpecialSessionStatus.scheduled) {
        await ref.read(specialSessionRepositoryProvider).markStarted(request);
      } else if (request.status != SpecialSessionStatus.started) {
        throw StateError('This session is not ready to start.');
      }
      if (!context.mounted) return;
      final query = Uri(queryParameters: {
        'specialSessionId': request.id,
        'discipleId': request.discipleId,
        'lessonId': request.lessonId,
        'week': '${request.week}',
        'day': '${request.day}',
      }).query;
      context.push(
        '/mentor-teach-lesson/${request.familyId}/pre-checkin?$query',
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start session: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(mentorSpecialSessionRequestsProvider);
    return requestsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) {
        final permissionDenied =
            error is FirebaseException && error.code == 'permission-denied';
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  permissionDenied
                      ? 'Firestore denied access to special-session requests. Deploy the latest firestore.rules, then retry.'
                      : 'Unable to load special-session requests: $error',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () =>
                      ref.invalidate(mentorSpecialSessionRequestsProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        );
      },
      data: (requests) {
        if (requests.isEmpty) {
          return const Center(
            child: Text('There are no special-session requests.'),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: requests.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final request = requests[index];
            final statusLabel = request.status == SpecialSessionStatus.scheduled
                ? 'Scheduled${request.scheduledAt == null ? '' : ' · ${DateFormat.yMMMd().add_jm().format(request.scheduledAt!)}'}'
                : request.status.name[0].toUpperCase() +
                    request.status.name.substring(1);
            return Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.discipleName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${request.familyName} · Week ${request.week}, Day ${request.day}\n$statusLabel',
                        ),
                      ],
                    ),
                    if (request.status == SpecialSessionStatus.pending) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => _decline(context, ref, request),
                            child: const Text('Decline'),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () => _schedule(context, ref, request),
                            child: const Text('Schedule'),
                          ),
                        ],
                      ),
                    ] else if (request.status ==
                            SpecialSessionStatus.scheduled ||
                        request.status == SpecialSessionStatus.started) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton(
                          onPressed: () => _start(context, ref, request),
                          child: Text(
                            request.status == SpecialSessionStatus.started
                                ? 'Resume'
                                : 'Start',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _decline(
    BuildContext context,
    WidgetRef ref,
    SpecialSessionRequestModel request,
  ) async {
    try {
      await ref
          .read(specialSessionRepositoryProvider)
          .rejectRequest(request.id);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not decline request: $error')),
        );
      }
    }
  }
}

String _formatTimestamp(DateTime timestamp, AppLocalizations l10n) {
  final now = DateTime.now();
  final difference = now.difference(timestamp);
  if (difference.inDays == 0 && now.day == timestamp.day) {
    return DateFormat.jm().format(timestamp);
  } else if (difference.inDays == 1 ||
      (difference.inDays == 0 && now.day != timestamp.day)) {
    return l10n.yesterday;
  } else if (difference.inDays < 7) {
    return DateFormat.E().format(timestamp);
  }
  return DateFormat('MM/dd/yyyy').format(timestamp);
}
