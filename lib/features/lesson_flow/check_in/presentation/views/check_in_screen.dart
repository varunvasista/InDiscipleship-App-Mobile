import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/core/navigation/navigation_helper.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/progress_tracker.dart';
import 'package:indiscipleship/features/lesson_flow/check_in/presentation/widgets/attendance_card.dart';
import 'package:indiscipleship/features/lesson_flow/check_in/presentation/widgets/previous_challenge_card.dart';
import 'package:indiscipleship/features/lesson_flow/check_in/presentation/widgets/check_in_reflection_card.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/providers/lesson_provider.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_app_bar.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_unavailable_view.dart';
import 'package:indiscipleship/features/lesson_flow/check_in/providers/attendance_notifier.dart';
import 'package:indiscipleship/repositories/attendance_repository.dart';
import 'package:indiscipleship/models/attendance_model.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';
import 'package:indiscipleship/features/mentor/providers/teaching_providers.dart';
import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';

class CheckInScreen extends ConsumerStatefulWidget {
  const CheckInScreen({super.key});

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen> {
  bool _isSaving = false;
  final _reflectionKey = GlobalKey<CheckInReflectionCardState>();

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;

    final lessonAsync = ref.watch(currentLessonProvider);

    return Scaffold(
      appBar: const LessonAppBar(),
      body: SafeArea(
        child: lessonAsync.when(
          data: (lesson) {
            if (lesson == null) {
              return LessonUnavailableView(
                onRefresh: () {
                  ref.invalidate(userProgressStreamProvider);
                  ref.invalidate(currentLessonProvider);
                },
              );
            }

            return Column(
              children: [
                const ProgressTracker(activeStageIndex: 0),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      children: [
                        const AttendanceCard(),
                        const SizedBox(height: 24),
                        CheckInReflectionCard(key: _reflectionKey),
                        const SizedBox(height: 24),
                        const PreviousChallengeCard(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                _buildBottomAction(context, localization),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        ),
      ),
    );
  }

  Widget _buildBottomAction(
    BuildContext context,
    AppLocalizations localization,
  ) {
    final attendanceState = ref.watch(attendanceNotifierProvider);
    final isCompleted =
        attendanceState.documentStatus == AttendanceDocumentStatus.completed;
    final hasPendingCorrections = attendanceState.hasPendingCorrections;

    String buttonText = localization.markCompleteAndContinue;
    if (isCompleted) {
      buttonText = hasPendingCorrections ? "Save Corrections" : "Continue";
    }

    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isSaving ? null : _handleMarkComplete,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGold,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: _isSaving
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                buttonText,
                style: GoogleFonts.manrope(
                    fontSize: 16, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }

  Future<void> _handleMarkComplete() async {
    if (_isSaving) return;
    if (_reflectionKey.currentState?.value.trim().isNotEmpty != true) {
      _showSaveError('Please complete reflection before continuing.');
      return;
    }
    setState(() => _isSaving = true);

    try {
      final session = ref.read(activeLessonSessionProvider);
      final progress = session.userProgress;
      await _reflectionKey.currentState!.save();

      if (session.isTeaching &&
          session.teachingFamilyId != null &&
          progress != null) {
        final specialSessionRequestId =
            ref.read(teachingSpecialSessionRequestIdProvider);
        final specialSessionDiscipleId =
            ref.read(teachingSpecialDiscipleIdProvider);
        if ((specialSessionRequestId == null) !=
            (specialSessionDiscipleId == null)) {
          _showSaveError('Special-session details are incomplete.');
          return;
        }
        final isSpecialSession =
            specialSessionRequestId != null && specialSessionDiscipleId != null;
        final familyId = session.teachingFamilyId!;
        final lessonId = progress.currentLessonId;
        final week = progress.currentWeek;
        final day = progress.currentDay;

        final members = ref.read(elijahFamilyMembersProvider(familyId)).value;
        if (members == null) {
          _showSaveError('Unable to load family members. Please try again.');
          return;
        }

        var disciples = members
            .where(
              (member) =>
                  member.role == 'disciple' &&
                  member.mentorConnected &&
                  member.elijahFamilyId == familyId,
            )
            .toList();
        if (isSpecialSession) {
          disciples = disciples
              .where((member) => member.uid == specialSessionDiscipleId)
              .toList();
          if (disciples.isEmpty) {
            _showSaveError(
              'The requested disciple is no longer assigned to this family.',
            );
            return;
          }
        }

        if (disciples.isEmpty) {
          _showSaveError('No connected disciples found in this family.');
          return;
        }

        final attendanceState = ref.read(attendanceNotifierProvider);
        final unmarked = disciples.where((member) {
          return (attendanceState.selections[member.uid] ??
                  AttendanceStatus.unmarked) ==
              AttendanceStatus.unmarked;
        }).toList();

        if (unmarked.isNotEmpty) {
          _showSaveError(
            'Please mark Present or Absent for all disciples. '
            '${unmarked.length} still unmarked.',
          );
          return;
        }

        if (!isSpecialSession) {
          final unselectedChallenges = disciples.where((member) {
            return !attendanceState.challengeSelections
                    .containsKey(member.uid) ||
                attendanceState.challengeSelections[member.uid] == null;
          }).toList();

          if (unselectedChallenges.isNotEmpty) {
            _showSaveError(
              'Please select Completed or Not Completed for every disciple. '
              '${unselectedChallenges.length} still unselected.',
            );
            return;
          }
        }

        final familyDetails =
            ref.read(elijahFamilyDetailsStreamProvider(familyId)).value;
        final profile = ref.read(userProfileStreamProvider).value;
        final mentorId = profile?.uid ?? '';
        final mentorName = profile?.fullName ?? 'Mentor';

        if (mentorId.isEmpty) {
          _showSaveError(
              'Could not identify the current mentor. Please retry.');
          return;
        }

        final existingDoc =
            await ref.read(attendanceRepositoryProvider).getAttendance(
                  familyId: familyId,
                  lessonId: lessonId,
                  week: week,
                  day: day,
                );

        final now = DateTime.now();
        final records = <String, DiscipleAttendanceRecord>{};

        for (final member in disciples) {
          final selectedAttendance = attendanceState.selections[member.uid]!;
          final selectedChallenge =
              attendanceState.challengeSelections[member.uid];

          records[member.uid] = DiscipleAttendanceRecord(
            discipleName: member.fullName,
            status: selectedAttendance,
            markedAt:
                selectedAttendance == AttendanceStatus.unmarked ? null : now,
            isPreviousChallenge: isSpecialSession
                ? attendanceState.challengeSelections[member.uid] ??
                    existingDoc?.records[member.uid]?.isPreviousChallenge
                : selectedChallenge!,
          );
        }

        final model = FamilyAttendanceModel(
          id: existingDoc?.id ?? '',
          familyId: familyId,
          familyName: familyDetails?.familyName ??
              existingDoc?.familyName ??
              'Unknown Family',
          lessonId: lessonId,
          week: week,
          day: day,
          status: AttendanceDocumentStatus.completed,
          markedBy: mentorId,
          mentorName: mentorName,
          createdAt: existingDoc?.createdAt ?? now,
          updatedAt: now,
          completedAt: existingDoc?.completedAt ?? now,
          records: records,
          attendanceCorrections: existingDoc?.attendanceCorrections ?? const [],
        );

        final result = await ref
            .read(attendanceRepositoryProvider)
            .saveAttendance(
              attendanceModel: model,
              currentMentorUid: mentorId,
              isCorrection: attendanceState.documentStatus ==
                      AttendanceDocumentStatus.completed ||
                  isSpecialSession,
              specialSessionRequestId:
                  isSpecialSession ? specialSessionRequestId : null,
              specialSessionDiscipleId:
                  isSpecialSession ? specialSessionDiscipleId : null,
              userProgressRepository: ref.read(userProgressRepositoryProvider),
            );

        if (!result.success && !result.alreadyCompleted) {
          _showSaveError(
              'Failed to save attendance: ${result.error ?? 'Unknown error'}');
          return;
        }

        // Refresh saved values so the UI reflects what Firestore now contains.
        await ref
            .read(attendanceNotifierProvider.notifier)
            .load(familyId, lessonId, week, day, forceRefresh: true);
      }

      if (progress != null) {
        await session.controller.completeStage(
          uid: progress.uid,
          lessonId: progress.currentLessonId,
          stage: LessonStage.checkIn,
          week: progress.currentWeek,
          day: progress.currentDay,
          journeyType: progress.journeyType,
        );
      }

      if (!mounted) return;
      setState(() => _isSaving = false);

      final prefix = progress?.journeyType == 'without_mentor' ? '/wm-' : '/';
      NavigationHelper.pushLessonRoute(
        context,
        isTeaching: session.isTeaching,
        routePath: '${prefix}connect',
        familyId: session.teachingFamilyId,
        isReview: session.sessionType == LessonSessionType.review,
        lessonId: session.userProgress?.currentLessonId,
      );
    } catch (e, stack) {
      debugPrint('Failed to save check-in: $e');
      debugPrintStack(stackTrace: stack);
      _showSaveError('Could not continue. Please try again: $e');
    } finally {
      if (mounted && _isSaving) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showSaveError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
