import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/profile/data/models/user_profile_model.dart';
import 'package:indiscipleship/models/attendance_model.dart';

import '../../../profile/providers/profile_providers.dart';
import '../../data/models/special_session_request_model.dart';
import '../../providers/special_session_providers.dart';

class SpecialSessionRequestScreen extends ConsumerStatefulWidget {
  final String familyId;
  final String familyName;
  final bool showAppBar;

  const SpecialSessionRequestScreen({
    super.key,
    required this.familyId,
    required this.familyName,
    this.showAppBar = true,
  });

  @override
  ConsumerState<SpecialSessionRequestScreen> createState() =>
      _SpecialSessionRequestScreenState();
}

class _SpecialSessionRequestScreenState
    extends ConsumerState<SpecialSessionRequestScreen> {
  final Set<String> _submittingRequests = {};

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProfileStreamProvider);
    final user = userAsync.value;
    if (user == null) {
      final loading = userAsync.isLoading;
      final content = Center(
        child: loading
            ? const CircularProgressIndicator()
            : const Text('Unable to load your profile. Please try again.'),
      );
      return widget.showAppBar
          ? Scaffold(
              appBar: AppBar(title: const Text('Absent chapter list')),
              body: content,
            )
          : content;
    }

    final lessons = ref.watch(absentFamilyLessonsProvider(
      (familyId: widget.familyId, discipleId: user.uid),
    ));
    final requests = ref.watch(discipleSpecialSessionRequestsProvider);
    final allRequests = requests.value ?? const <SpecialSessionRequestModel>[];
    final requestsAreLoading = requests.isLoading && !requests.hasValue;

    final content = lessons.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Unable to load absent lessons: $error'),
        ),
      ),
      data: (absentLessons) {
        if (absentLessons.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('There are no lessons marked absent for you.'),
            ),
          );
        }

        return Column(
          children: [
            if (requests.hasError)
              MaterialBanner(
                content: Text(
                  'Unable to load request statuses: ${requests.error}',
                ),
                actions: [
                  TextButton(
                    onPressed: () =>
                        ref.invalidate(discipleSpecialSessionRequestsProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: absentLessons.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final attendance = absentLessons[index];
                  final request = _requestForLesson(
                    allRequests,
                    attendance.lessonId,
                    user.uid,
                  );
                  final requestId =
                      '${attendance.familyId}_${attendance.lessonId}_${user.uid}';
                  final isSubmitting = _submittingRequests.contains(requestId);
                  final isActiveRequest = request != null &&
                      (request.status == SpecialSessionStatus.pending ||
                          request.status == SpecialSessionStatus.scheduled ||
                          request.status == SpecialSessionStatus.started);

                  return Card(
                    child: ListTile(
                      title: Text(
                          'Week ${attendance.week}, Day ${attendance.day}'),
                      subtitle: Text(widget.familyName),
                      trailing: FilledButton(
                        onPressed: isActiveRequest ||
                                isSubmitting ||
                                requestsAreLoading ||
                                requests.hasError
                            ? null
                            : () => _requestSession(
                                  attendance: attendance,
                                  disciple: user,
                                  requestId: requestId,
                                ),
                        child: isSubmitting || requestsAreLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                isActiveRequest
                                    ? request.status ==
                                            SpecialSessionStatus.pending
                                        ? 'Requested'
                                        : request.status ==
                                                SpecialSessionStatus.scheduled
                                            ? 'Scheduled'
                                            : 'In progress'
                                    : request == null
                                        ? 'Request'
                                        : 'Request again',
                              ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );

    return widget.showAppBar
        ? Scaffold(
            appBar: AppBar(title: const Text('Absent chapter list')),
            body: content,
          )
        : content;
  }

  SpecialSessionRequestModel? _requestForLesson(
    List<SpecialSessionRequestModel> requests,
    String lessonId,
    String discipleId,
  ) {
    for (final request in requests) {
      if (request.familyId == widget.familyId &&
          request.lessonId == lessonId &&
          request.discipleId == discipleId) {
        return request;
      }
    }
    return null;
  }

  Future<void> _requestSession({
    required FamilyAttendanceModel attendance,
    required UserProfileModel disciple,
    required String requestId,
  }) async {
    setState(() => _submittingRequests.add(requestId));
    try {
      await ref.read(specialSessionRepositoryProvider).requestMissedLesson(
            attendance: attendance,
            disciple: disciple,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session request sent to your mentor.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Request failed: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _submittingRequests.remove(requestId));
    }
  }
}
