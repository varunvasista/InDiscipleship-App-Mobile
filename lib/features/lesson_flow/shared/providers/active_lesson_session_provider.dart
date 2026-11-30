import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';

import 'package:indiscipleship/features/user_progress/data/models/lesson_completion_result.dart';

abstract class LessonSessionController {
  Future<LessonCompletionResult> markLessonComplete({
    required String uid,
    required int week,
    required int day,
    required String lessonId,
    required int timeSpent,
    bool isMentorControlled = false,
  });

  Future<LessonCompletionResult> completeStage({
    required String uid,
    required String lessonId,
    required LessonStage stage,
    required int week,
    required int day,
    required String journeyType,
    bool isMentorControlled = false,
  });

  Future<void> updateCurrentStage(String uid, String stage);

  Future<void> updateCurrentWeekDay(String uid, int week, int day);

  Future<void> completeMentorLedLesson({
    required String familyId,
    required String mentorUid,
    required String lessonId,
    required int week,
    required int day,
  });
}

enum LessonSessionType {
  active,
  review,
}

class ActiveLessonSession {
  final UserProgressModel? userProgress;
  final LessonProgressModel? lessonProgress;
  final LessonSessionController controller;
  final bool isTeaching;
  final String? teachingFamilyId;
  final LessonSessionType sessionType;

  ActiveLessonSession({
    required this.userProgress,
    required this.lessonProgress,
    required this.controller,
    required this.isTeaching,
    this.teachingFamilyId,
    this.sessionType = LessonSessionType.active,
  });
}

// Default provider implementation uses the standard disciple logic.
// This gets overridden for the mentor teaching flow.
final activeLessonSessionProvider = Provider<ActiveLessonSession>((ref) {
  final userProgress = ref.watch(userProgressStreamProvider).value;
  final lessonProgress = ref.watch(currentLessonProgressStreamProvider).value;

  // Inject the isMentorControlled flag from the profile
  final profile = ref.watch(profileProvider).value;
  final bool isMentorControlled = profile?.isMentorControlled ?? false;

  // Create an inline wrapper for the disciple controller
  final controllerWrapper =
      _DiscipleLessonSessionControllerWrapper(ref, isMentorControlled);

  return ActiveLessonSession(
    userProgress: userProgress,
    lessonProgress: lessonProgress,
    controller: controllerWrapper,
    isTeaching: false,
    teachingFamilyId: null,
  );
});

class _DiscipleLessonSessionControllerWrapper
    implements LessonSessionController {
  final Ref _ref;
  final bool _isMentorControlled;

  _DiscipleLessonSessionControllerWrapper(this._ref, this._isMentorControlled);

  @override
  Future<LessonCompletionResult> markLessonComplete({
    required String uid,
    required int week,
    required int day,
    required String lessonId,
    required int timeSpent,
    bool isMentorControlled = false,
  }) async {
    return _ref
        .read(userProgressControllerProvider.notifier)
        .markLessonComplete(
          uid: uid,
          week: week,
          day: day,
          lessonId: lessonId,
          timeSpent: timeSpent,
          isMentorControlled: _isMentorControlled,
        );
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
    return _ref.read(userProgressControllerProvider.notifier).completeStage(
          uid: uid,
          lessonId: lessonId,
          stage: stage,
          week: week,
          day: day,
          journeyType: journeyType,
          isMentorControlled: _isMentorControlled,
        );
  }

  @override
  Future<void> updateCurrentStage(String uid, String stage) {
    return _ref
        .read(userProgressControllerProvider.notifier)
        .updateCurrentStage(uid, stage);
  }

  @override
  Future<void> updateCurrentWeekDay(String uid, int week, int day) {
    return _ref
        .read(userProgressControllerProvider.notifier)
        .updateCurrentWeekDay(uid, week, day);
  }

  @override
  Future<void> completeMentorLedLesson({
    required String familyId,
    required String mentorUid,
    required String lessonId,
    required int week,
    required int day,
  }) async {
    return _ref
        .read(userProgressControllerProvider.notifier)
        .completeMentorLedLesson(
          familyId: familyId,
          mentorUid: mentorUid,
          lessonId: lessonId,
          week: week,
          day: day,
        );
  }
}
