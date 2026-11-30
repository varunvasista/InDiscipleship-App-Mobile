import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import '../models/lesson_model.dart';
import '../repositories/lesson_repository.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart'
    as new_progress;
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';

final lessonRepositoryProvider = Provider<LessonRepository>((ref) {
  return LessonRepositoryImpl();
});

/// Stream of all published lessons
final lessonsProvider = StreamProvider<List<LessonModel>>((ref) {
  final repo = ref.watch(lessonRepositoryProvider);
  return repo.watchPublishedLessons();
});

final lessonByIdProvider =
    Provider.family<AsyncValue<LessonModel?>, String?>((ref, lessonId) {
  if (lessonId == null) return const AsyncData(null);
  final lessonsAsync = ref.watch(lessonsProvider);

  if (lessonsAsync.isLoading) {
    return const AsyncLoading();
  }

  if (lessonsAsync.hasError) {
    return AsyncError(lessonsAsync.error!, lessonsAsync.stackTrace!);
  }

  final lessons = lessonsAsync.value ?? [];
  try {
    return AsyncData(lessons.firstWhere((l) => l.lessonId == lessonId));
  } catch (_) {
    debugPrint('lessonByIdProvider: NO LESSON found for id=$lessonId');
    return const AsyncData(null);
  }
});

final currentLessonProvider = Provider<AsyncValue<LessonModel?>>((ref) {
  final session = ref.watch(activeLessonSessionProvider);

  if (!session.isTeaching && session.sessionType != LessonSessionType.review) {
    final progressAsync = ref.watch(new_progress.userProgressStreamProvider);
    if (progressAsync.isLoading) {
      return const AsyncLoading();
    }
    if (progressAsync.hasError) {
      return AsyncError(progressAsync.error!, progressAsync.stackTrace!);
    }
  }

  return ref.watch(lessonByIdProvider(session.userProgress?.currentLessonId));
}, dependencies: [
  activeLessonSessionProvider,
  new_progress.userProgressStreamProvider,
  lessonsProvider, // wait, lessonByIdProvider is a family, so we just list the global providers we might need... wait, Riverpod allows not specifying dependencies for families if they aren't overridden.
]);
