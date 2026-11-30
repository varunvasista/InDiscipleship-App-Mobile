import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/user_progress_repository.dart';
import '../data/models/user_progress_model.dart';
import '../presentation/controllers/user_progress_controller.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';

final userProgressRepositoryProvider = Provider<UserProgressRepository>((ref) {
  return UserProgressRepositoryImpl();
});

final userProgressStreamProvider = StreamProvider<UserProgressModel>((ref) {
  final repository = ref.watch(userProgressRepositoryProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  final username = prefs.getString('current_username');

  if (username == null || username.isEmpty) {
    return Stream.value(UserProgressModel(
      uid: 'Guest',
      journeyType: 'without_mentor',
      currentWeek: 1,
      currentDay: 1,
      currentLessonId: 'week01_day01',
      completedLessons: 0,
      completedWeeks: 0,
      completionPercentage: 0.0,
      dayStreak: 0,
      totalMinutesSpent: 0,
      programCompleted: false,
    ));
  }

  return repository.watchUserProgress(username.trim().toLowerCase());
});

final discipleProgressStreamProvider =
    StreamProvider.family<UserProgressModel?, String>((ref, uid) {
  final repository = ref.watch(userProgressRepositoryProvider);
  return repository.watchUserProgress(uid);
});

final completedLessonIdsStreamProvider =
    StreamProvider.family<Set<String>, String>((ref, discipleId) {
  final repository = ref.watch(userProgressRepositoryProvider);
  return repository.watchCompletedLessonIds(discipleId);
});

final lessonProgressStreamProvider =
    StreamProvider.family<LessonProgressModel?, String>((ref, compositeKey) {
  final parts = compositeKey.split('_');
  if (parts.length < 3) return Stream.value(null);
  final uid = parts[0];
  final lessonId = '${parts[1]}_${parts[2]}';
  final journeyType =
      parts.length > 3 ? parts.sublist(3).join('_') : 'without_mentor';

  final repository = ref.watch(userProgressRepositoryProvider);
  return repository.watchLessonProgress(uid, lessonId, journeyType);
});

final lessonProgressByIdStreamProvider = StreamProvider.family<
    LessonProgressModel?,
    ({String uid, String lessonId, String journeyType})>((ref, args) {
  final repository = ref.watch(userProgressRepositoryProvider);
  return repository.watchLessonProgress(
    args.uid,
    args.lessonId,
    args.journeyType,
  );
});

final currentLessonProgressStreamProvider =
    StreamProvider<LessonProgressModel?>((ref) {
  final repository = ref.watch(userProgressRepositoryProvider);
  final progressAsync = ref.watch(userProgressStreamProvider);
  final progress = progressAsync.value;
  if (progress == null) {
    return Stream.value(null);
  }
  return repository.watchLessonProgress(
    progress.uid,
    progress.currentLessonId,
    progress.journeyType,
  );
});

final userProgressControllerProvider =
    NotifierProvider<UserProgressController, AsyncValue<void>>(
  UserProgressController.new,
);
