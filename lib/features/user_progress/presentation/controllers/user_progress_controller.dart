import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_progress_providers.dart';
import '../../data/models/user_progress_model.dart';
import '../../data/models/lesson_completion_result.dart';
import '../../../profile/providers/profile_providers.dart';

class UserProgressController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  Future<LessonCompletionResult> markLessonComplete({
    required String uid,
    required int week,
    required int day,
    required String lessonId,
    required int timeSpent,
    bool isMentorControlled = false,
  }) async {
    state = const AsyncValue.loading();
    try {
      final isMentor =
          ref.read(userProfileStreamProvider).value?.isMentorControlled ??
              isMentorControlled;
      final repository = ref.read(userProgressRepositoryProvider);
      final result = await repository.markLessonComplete(
        uid: uid,
        week: week,
        day: day,
        lessonId: lessonId,
        timeSpent: timeSpent,
        isMentorControlled: isMentor,
      );
      state = const AsyncValue.data(null);
      return result;
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }

  Future<LessonCompletionResult> completeStage({
    required String uid,
    required String lessonId,
    required LessonStage stage,
    required int week,
    required int day,
    required String journeyType,
    bool isMentorControlled = false,
  }) async {
    state = const AsyncValue.loading();
    try {
      final isMentor =
          ref.read(userProfileStreamProvider).value?.isMentorControlled ??
              isMentorControlled;
      final repository = ref.read(userProgressRepositoryProvider);
      final result = await repository.completeStage(
        uid: uid,
        lessonId: lessonId,
        stage: stage,
        week: week,
        day: day,
        journeyType: journeyType,
        isMentorControlled: isMentor,
      );
      state = const AsyncValue.data(null);
      return result;
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }

  Future<void> updateCurrentStage(String uid, String stage) async {
    state = const AsyncValue.loading();
    try {
      final isMentor =
          ref.read(userProfileStreamProvider).value?.isMentorControlled ??
              false;
      final repository = ref.read(userProgressRepositoryProvider);
      await repository.updateCurrentStage(uid, stage,
          isMentorControlled: isMentor);
      state = const AsyncValue.data(null);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> updateCurrentWeekDay(String uid, int week, int day) async {
    state = const AsyncValue.loading();
    try {
      final isMentor =
          ref.read(userProfileStreamProvider).value?.isMentorControlled ??
              false;
      final repository = ref.read(userProgressRepositoryProvider);
      await repository.updateCurrentWeekDay(uid, week, day,
          isMentorControlled: isMentor);
      state = const AsyncValue.data(null);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> completeMentorLedLesson({
    required String familyId,
    required String mentorUid,
    required String lessonId,
    required int week,
    required int day,
    String? targetDiscipleId,
  }) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(userProgressRepositoryProvider);
      await repository.completeMentorLedLesson(
        familyId: familyId,
        mentorUid: mentorUid,
        lessonId: lessonId,
        week: week,
        day: day,
        targetDiscipleId: targetDiscipleId,
      );
      state = const AsyncValue.data(null);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }
}
