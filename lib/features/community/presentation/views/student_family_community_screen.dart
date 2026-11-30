import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../common/widgets/app_bottom_navigation.dart';
import '../../data/models/special_session_request_model.dart';
import '../../providers/special_session_providers.dart';
import 'family_chat_screen.dart';
import 'special_session_request_screen.dart';

class StudentFamilyCommunityScreen extends StatelessWidget {
  final String familyId;
  final String familyName;

  const StudentFamilyCommunityScreen({
    super.key,
    required this.familyId,
    required this.familyName,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(familyName),
          bottom: const TabBar(
            tabs: [
              Tab(
                // icon: Icon(Icons.chat_bubble_outline),
                 text: 'Chat'),
              Tab(
                  // icon: Icon(Icons.menu_book_outlined),
                  text: 'Absent chapters'),
              Tab(
                  // icon: Icon(Icons.event_available_outlined),
                  text: 'Special sessions'),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNavigation(currentIndex: 3),
        body: TabBarView(
          children: [
            FamilyChatScreen(
              familyId: familyId,
              familyName: familyName,
              showAppBar: false,
            ),
            SpecialSessionRequestScreen(
              familyId: familyId,
              familyName: familyName,
              showAppBar: false,
            ),
            const _StudentSpecialSessionsList(),
          ],
        ),
      ),
    );
  }
}

class _StudentSpecialSessionsList extends ConsumerWidget {
  const _StudentSpecialSessionsList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(discipleSpecialSessionRequestsProvider);
    return requestsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Unable to load your special sessions: $error',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () =>
                    ref.invalidate(discipleSpecialSessionRequestsProvider),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      data: (requests) {
        if (requests.isEmpty) {
          return const Center(
            child: Text('You have no special-session requests yet.'),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: requests.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) =>
              _SpecialSessionRequestTile(request: requests[index]),
        );
      },
    );
  }
}

class _SpecialSessionRequestTile extends StatelessWidget {
  final SpecialSessionRequestModel request;

  const _SpecialSessionRequestTile({required this.request});

  @override
  Widget build(BuildContext context) {
    final scheduledAt = request.scheduledAt;
    final subtitle = StringBuffer(
      'Week ${request.week}, Day ${request.day}\n'
      '${_statusLabel(request.status)}',
    );
    if (scheduledAt != null) {
      subtitle.write('\n${DateFormat.yMMMd().add_jm().format(scheduledAt)}');
    }
    final canJoin = request.status == SpecialSessionStatus.scheduled ||
        request.status == SpecialSessionStatus.started;

    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.menu_book_outlined),
        ),
        title: Text('Chapter ${request.week}.${request.day}'),
        subtitle: Text(subtitle.toString()),
        isThreeLine: true,
        onTap: canJoin ? () => _joinSession(context) : null,
        trailing: canJoin
            ? FilledButton(
                onPressed: () => _joinSession(context),
                child: const Text('Join'),
              )
            : null,
      ),
    );
  }

  void _joinSession(BuildContext context) {
    final uri = Uri(
      path: '/check-in',
      queryParameters: {
        'reviewMode': 'true',
        'specialSessionId': request.id,
        'discipleId': request.discipleId,
        'lessonId': request.lessonId,
        'week': '${request.week}',
        'day': '${request.day}',
      },
    );
    context.push(uri.toString());
  }

  String _statusLabel(SpecialSessionStatus status) {
    switch (status) {
      case SpecialSessionStatus.pending:
        return 'Waiting for mentor response';
      case SpecialSessionStatus.scheduled:
        return 'Session scheduled';
      case SpecialSessionStatus.started:
        return 'Session in progress';
      case SpecialSessionStatus.completed:
        return 'Session completed';
      case SpecialSessionStatus.rejected:
        return 'Request declined';
    }
  }
}
