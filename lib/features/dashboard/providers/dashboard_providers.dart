import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/dashboard_repository.dart';
import '../data/models/user_model.dart';
import '../data/models/journey_model.dart';
import '../data/models/community_update_model.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository();
});

final userProvider = FutureProvider<UserModel?>((ref) async {
  final prefs = ref.watch(sharedPreferencesProvider);
  final username = prefs.getString('current_username');
  if (username == null || username.isEmpty) return null;

  final repository = ref.read(dashboardRepositoryProvider);
  final userBase = await repository.getCurrentUser(username);
  if (userBase == null) return null;

  final progressAsync = ref.watch(userProgressStreamProvider);
  return progressAsync.when(
    data: (progress) {
      return userBase.copyWith(
        currentWeek: progress.currentWeek,
        currentDay: progress.currentDay,
        currentLessonId: progress.currentLessonId,
        completedLessons: progress.completedLessons,
        programProgress: progress.completionPercentage,
        dayStreak: progress.dayStreak,
        badges: progress.completedWeeks,
        programCompleted: progress.programCompleted,
        progressUpdatedAt: progress.lastCompletedAt,
      );
    },
    loading: () => userBase,
    error: (_, __) => userBase,
  );
});

final currentJourneyProvider = FutureProvider<JourneyModel?>((ref) async {
  final user = await ref.watch(userProvider.future);
  final repository = ref.read(dashboardRepositoryProvider);

  if (user == null) {
    return repository.getJourney(12, 3);
  }

  return repository.getJourney(user.currentWeek, user.currentDay);
});

final communityUpdatesProvider = FutureProvider<List<CommunityUpdateModel>>((
  ref,
) async {
  final repository = ref.read(dashboardRepositoryProvider);
  return repository.getLatestCommunityUpdates();
});
