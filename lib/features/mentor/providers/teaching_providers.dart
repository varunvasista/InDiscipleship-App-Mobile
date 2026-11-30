import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';
import 'package:indiscipleship/features/mentor/domain/models/family_active_lesson_model.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';

import 'package:indiscipleship/features/user_progress/data/models/lesson_completion_result.dart';
import 'package:indiscipleship/features/community/providers/special_session_providers.dart';

// Provides the active family ID that the mentor is currently teaching.
// This should be set via ProviderScope override in the route builder.
final teachingContextFamilyIdProvider = Provider<String>((ref) {
  throw UnimplementedError(
      'teachingContextFamilyIdProvider must be overridden');
});

final teachingSpecialSessionRequestIdProvider =
    Provider<String?>((ref) => null);
final teachingSpecialDiscipleIdProvider = Provider<String?>((ref) => null);
final teachingSpecialLessonProvider =
    Provider<FamilyActiveLessonModel?>((ref) => null);

// Stream of the family's active lesson document.
final teachingFamilyActiveLessonStreamProvider =
    StreamProvider<FamilyActiveLessonModel?>((ref) {
  final familyId = ref.watch(teachingContextFamilyIdProvider);
  final specialLesson = ref.watch(teachingSpecialLessonProvider);
  if (specialLesson != null) return Stream.value(specialLesson);
  final repo = ref.watch(elijahFamilyRepositoryProvider);
  debugPrint(
      'teachingFamilyActiveLessonStreamProvider called for familyId=$familyId');
  return repo.watchFamilyActiveLesson(familyId);
}, dependencies: [
  teachingContextFamilyIdProvider,
  elijahFamilyRepositoryProvider,
  teachingSpecialLessonProvider,
]);

// Holds the transient UI state for the lesson being taught.
class TeachingLessonState {
  final Set<LessonStage> completedStages;

  TeachingLessonState({
    this.completedStages = const {},
  });

  TeachingLessonState copyWith({
    Set<LessonStage>? completedStages,
  }) {
    return TeachingLessonState(
      completedStages: completedStages ?? this.completedStages,
    );
  }
}

class TeachingLessonStateNotifier extends Notifier<TeachingLessonState> {
  @override
  TeachingLessonState build() {
    return TeachingLessonState();
  }

  void reset() {
    state = TeachingLessonState();
  }

  void completeStage(LessonStage stage) {
    state = state.copyWith(
      completedStages: {...state.completedStages, stage},
    );
  }
}

final teachingLessonStateProvider =
    NotifierProvider<TeachingLessonStateNotifier, TeachingLessonState>(
        TeachingLessonStateNotifier.new);

class TeachingLessonController implements LessonSessionController {
  final Ref _ref;

  TeachingLessonController(this._ref);

  @override
  Future<LessonCompletionResult> markLessonComplete({
    required String uid,
    required int week,
    required int day,
    required String lessonId,
    required int timeSpent,
    bool isMentorControlled = false,
  }) async {
    // In teaching mode, we clear the local state to reset the UI if they finish it.
    _ref.read(teachingLessonStateProvider.notifier).reset();

    // And advance the family lesson in Firestore so they are ready for the next day.
    final familyId = _ref.read(teachingContextFamilyIdProvider);
    final repo = _ref.read(elijahFamilyRepositoryProvider);
    final userProgressRepo = _ref.read(userProgressRepositoryProvider);

    final discipleIds = await repo.getFamilyDisciples(familyId);
    for (final discipleId in discipleIds) {
      await userProgressRepo.markLessonComplete(
        uid: discipleId,
        week: week,
        day: day,
        lessonId: lessonId,
        timeSpent: timeSpent,
      );
    }

    await repo.advanceFamilyLesson(familyId, week, day, uid);

    return const LessonCompletionResult(
      lessonCompleted: true,
      justGraduated: false, // Mentors don't graduate while teaching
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
    // Only update in-memory state.
    _ref.read(teachingLessonStateProvider.notifier).completeStage(stage);

    return const LessonCompletionResult(
      lessonCompleted: false, // Teaching progress is virtual
      justGraduated: false,
    );
  }

  @override
  Future<void> updateCurrentStage(String uid, String stage) async {
    // No-op for mentors teaching.
  }

  @override
  Future<void> updateCurrentWeekDay(String uid, int week, int day) async {
    // No-op for mentors teaching.
  }

  @override
  Future<void> completeMentorLedLesson({
    required String familyId,
    required String mentorUid,
    required String lessonId,
    required int week,
    required int day,
  }) async {
    final teachingState = _ref.read(teachingLessonStateProvider.notifier);
    final requestId = _ref.read(teachingSpecialSessionRequestIdProvider);
    final discipleId = _ref.read(teachingSpecialDiscipleIdProvider);
    final userProgressController =
        _ref.read(userProgressControllerProvider.notifier);
    final userProgressRepository = _ref.read(userProgressRepositoryProvider);
    final specialSessionRepository =
        _ref.read(specialSessionRepositoryProvider);

    try {
      if (requestId != null && discipleId == null) {
        throw StateError(
          'The special-session request has no associated student.',
        );
      }

      await userProgressController.completeMentorLedLesson(
        familyId: familyId,
        mentorUid: mentorUid,
        lessonId: lessonId,
        week: week,
        day: day,
        targetDiscipleId: discipleId,
      );
      if (discipleId != null) {
        await userProgressRepository.syncDiscipleToFamilyActiveLesson(
          familyId: familyId,
          discipleId: discipleId,
          completedLessonId: lessonId,
        );
      }
      if (requestId != null) {
        await specialSessionRepository.markCompleted(requestId);
      }
    } finally {
      teachingState.reset();
    }
  }
}

final teachingActiveLessonSessionProvider =
    Provider<ActiveLessonSession>((ref) {
  final familyId = ref.watch(teachingContextFamilyIdProvider);
  final familyLesson = ref.watch(teachingSpecialLessonProvider) ??
      ref.watch(teachingFamilyActiveLessonStreamProvider).value;
  final transientState = ref.watch(teachingLessonStateProvider);

  if (familyLesson == null) {
    return ActiveLessonSession(
      userProgress: null,
      lessonProgress: null,
      controller: TeachingLessonController(ref),
      isTeaching: true,
      teachingFamilyId: familyId,
    );
  }

  // Map the FamilyActiveLessonModel into a UserProgressModel for the UI to consume.
  final mockUserProgress = UserProgressModel(
    uid: 'mentor-teaching',
    journeyType: 'with_mentor',
    currentWeek: familyLesson.week,
    currentDay: familyLesson.day,
    currentLessonId: familyLesson.lessonId,
    completedLessons: ((familyLesson.week - 1) * 5) + (familyLesson.day - 1),
    completedWeeks: familyLesson.week - 1,
    completionPercentage: 0.0,
    dayStreak: 0,
    totalMinutesSpent: 0,
    programCompleted: familyLesson.week > 12,
  );

  debugPrint(
      'teachingActiveLessonSessionProvider generated mock: familyId=$familyId, lessonId=${familyLesson.lessonId}, week=${familyLesson.week}, day=${familyLesson.day}');

  // Map into a LessonProgressModel for the UI to consume.
  // We use the transient state's completedStages.
  final Map<LessonStage, bool> stagesMap = {
    LessonStage.preCheckin:
        transientState.completedStages.contains(LessonStage.preCheckin),
    LessonStage.checkIn:
        transientState.completedStages.contains(LessonStage.checkIn),
    LessonStage.connect:
        transientState.completedStages.contains(LessonStage.connect),
    LessonStage.discover:
        transientState.completedStages.contains(LessonStage.discover),
    LessonStage.challenge:
        transientState.completedStages.contains(LessonStage.challenge),
    LessonStage.stillThirsty:
        transientState.completedStages.contains(LessonStage.stillThirsty),
  };

  final mockLessonProgress = LessonProgressModel(
    lessonId: familyLesson.lessonId,
    week: familyLesson.week,
    day: familyLesson.day,
    stages: stagesMap,
    currentStage: LessonStage.preCheckin,
    totalStages: 6,
  );

  return ActiveLessonSession(
    userProgress: mockUserProgress,
    lessonProgress: mockLessonProgress,
    controller: TeachingLessonController(ref),
    isTeaching: true,
    teachingFamilyId: familyId,
  );
}, dependencies: [
  teachingContextFamilyIdProvider,
  teachingFamilyActiveLessonStreamProvider,
  teachingSpecialLessonProvider,
  teachingLessonStateProvider
]);
