import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/user_progress/data/models/lesson_completion_result.dart';

final reviewLessonProgressStreamProvider =
    StreamProvider.family<LessonProgressModel?, String>((ref, lessonId) {
  final userProgressAsync = ref.watch(userProgressStreamProvider);
  final userProgress = userProgressAsync.value;

  if (userProgress == null) {
    return Stream.value(null);
  }

  final repository = ref.watch(userProgressRepositoryProvider);
  return repository.watchLessonProgress(
      userProgress.uid, lessonId, userProgress.journeyType);
});

class ReviewLessonController implements LessonSessionController {
  @override
  Future<LessonCompletionResult> markLessonComplete({
    required String uid,
    required int week,
    required int day,
    required String lessonId,
    required int timeSpent,
    bool isMentorControlled = false,
  }) async {
    // No-op for review mode.
    return const LessonCompletionResult(
        lessonCompleted: true, justGraduated: false);
  }

  @override
  Future<LessonCompletionResult> completeStage({
    required String uid,
    required String lessonId,
    required LessonStage stage,
    required int week,
    required int day,
    required String journeyType,
    bool isMentorControlled = false,
  }) async {
    // No-op for review mode.
    return const LessonCompletionResult(
        lessonCompleted: true, justGraduated: false);
  }

  @override
  Future<void> updateCurrentStage(String uid, String stage) async {
    // No-op for review mode.
  }

  @override
  Future<void> updateCurrentWeekDay(String uid, int week, int day) async {
    // No-op for review mode.
  }

  @override
  Future<void> completeMentorLedLesson({
    required String familyId,
    required String mentorUid,
    required String lessonId,
    required int week,
    required int day,
  }) async {
    // No-op for review mode.
  }
}

final reviewLessonSessionProvider =
    Provider.family<ActiveLessonSession, String>((ref, lessonId) {
  final userProgress = ref.watch(userProgressStreamProvider).value;
  final lessonProgress =
      ref.watch(reviewLessonProgressStreamProvider(lessonId)).value;

  // Extract week and day from lessonId (e.g., 'week01_day01')
  final parts = lessonId.split('_');
  final week = parts.isNotEmpty
      ? int.tryParse(parts.first.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1
      : 1;
  final day = parts.length > 1
      ? int.tryParse(parts.last.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1
      : 1;

  final reviewUserProgress = UserProgressModel(
    uid: userProgress?.uid ?? 'review',
    journeyType: userProgress?.journeyType ?? 'without_mentor',
    currentWeek: week,
    currentDay: day,
    currentLessonId: lessonId,
    completedLessons: ((week - 1) * 5) + (day - 1),
    completedWeeks: week - 1,
    completionPercentage: 0,
    dayStreak: 0,
    totalMinutesSpent: 0,
    programCompleted: false,
  );

  return ActiveLessonSession(
    userProgress: reviewUserProgress,
    lessonProgress: lessonProgress,
    controller: ReviewLessonController(),
    isTeaching: false,
    teachingFamilyId: null,
    sessionType: LessonSessionType.review,
  );
});
