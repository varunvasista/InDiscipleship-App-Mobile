import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';

import '../../../../common/widgets/app_bottom_navigation.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../dashboard/presentation/widgets/app_drawer.dart';
import '../../../dashboard/presentation/widgets/dashboard_header.dart';
import '../widgets/continue_session_button.dart';
import '../widgets/session_stage_card.dart';
import '../widgets/today_progress_card.dart';
import 'package:indiscipleship/providers/lesson_provider.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/dashboard/providers/dashboard_providers.dart';
import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';

import 'package:indiscipleship/features/today/data/models/today_session_model.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_unavailable_view.dart';
import 'package:indiscipleship/core/navigation/navigation_helper.dart';

class TodayScreen extends ConsumerWidget {
  final bool isReview;
  final String? lessonId;
  final int? week;
  final int? day;

  const TodayScreen({
    super.key,
    this.isReview = false,
    this.lessonId,
    this.week,
    this.day,
  });

  String _getWeekTitle(int week, AppLocalizations l10n) {
    switch (week) {
      case 1:
        return l10n.week1Title;
      case 2:
        return l10n.week2Title;
      case 3:
        return l10n.week3Title;
      case 4:
        return l10n.week4Title;
      case 5:
        return l10n.week5Title;
      case 6:
        return l10n.week6Title;
      case 7:
        return l10n.week7Title;
      case 8:
        return l10n.week8Title;
      case 9:
        return l10n.week9Title;
      case 10:
        return l10n.week10Title;
      case 11:
        return l10n.week11Title;
      case 12:
        return l10n.week12Title;
      default:
        return 'Week $week';
    }
  }

  LessonStage? _stageIdToEnum(String id) {
    switch (id) {
      case 'pre_checkin':
        return LessonStage.preCheckin;
      case 'check_in':
        return LessonStage.checkIn;
      case 'connect':
        return LessonStage.connect;
      case 'discover':
        return LessonStage.discover;
      case 'challenge':
        return LessonStage.challenge;
      case 'still_thirsty':
        return LessonStage.stillThirsty;
      default:
        return null;
    }
  }

  List<SessionStageModel> _buildDynamicStages({
    required String journeyType,
    required LessonStage currentStageEnum,
    required bool isProgramCompleted,
    required LessonProgressModel? lessonProgress,
  }) {
    final List<SessionStageModel> rawStages = [
      if (journeyType != 'without_mentor')
        const SessionStageModel(
          id: 'pre_checkin',
          titleKey: 'todayStagePreCheckIn',
          subtitleKey: 'todayStagePreCheckInSubtitle',
          status: SessionStageStatus.upcoming,
          accentColor: AppColors.preCheckInColor,
          icon: Icons.check_circle_rounded,
        ),
      const SessionStageModel(
        id: 'check_in',
        titleKey: 'todayStageCheckIn',
        subtitleKey: 'todayStageCheckInSubtitle',
        status: SessionStageStatus.upcoming,
        accentColor: AppColors.checkInColor,
        icon: Icons.assignment_return_rounded,
      ),
      const SessionStageModel(
        id: 'connect',
        titleKey: 'todayStageConnect',
        subtitleKey: 'todayStageConnectSubtitle',
        status: SessionStageStatus.upcoming,
        accentColor: AppColors.connectColor,
        icon: Icons.hub_rounded,
      ),
      const SessionStageModel(
        id: 'discover',
        titleKey: 'todayStageDiscover',
        subtitleKey: 'todayStageDiscoverSubtitle',
        status: SessionStageStatus.upcoming,
        accentColor: AppColors.discoverColor,
        icon: Icons.menu_book_rounded,
      ),
      const SessionStageModel(
        id: 'challenge',
        titleKey: 'todayStageChallenge',
        subtitleKey: 'todayStageChallengeSubtitle',
        status: SessionStageStatus.upcoming,
        accentColor: AppColors.challengeColor,
        icon: Icons.bolt_rounded,
      ),
      const SessionStageModel(
        id: 'still_thirsty',
        titleKey: 'todayStageAreYouThirsty',
        subtitleKey: 'todayStageAreYouThirstySubtitle',
        status: SessionStageStatus.upcoming,
        accentColor: AppColors.stillThirstyColor,
        icon: Icons.water_drop_rounded,
      ),
    ];

    if (isProgramCompleted) {
      return rawStages
          .map((s) => SessionStageModel(
                id: s.id,
                titleKey: s.titleKey,
                subtitleKey: s.subtitleKey,
                status: SessionStageStatus.completed,
                accentColor: s.accentColor,
                icon: s.icon,
              ))
          .toList();
    }

    return rawStages.asMap().entries.map((entry) {
      final s = entry.value;
      final stageEnum = _stageIdToEnum(s.id);

      SessionStageStatus status = SessionStageStatus.upcoming;
      final isLessonCompleted = lessonProgress?.completed ?? false;
      final isCompleted = isLessonCompleted ||
          (stageEnum != null && (lessonProgress?.stages[stageEnum] ?? false));
      final isActive = !isLessonCompleted &&
          stageEnum != null &&
          stageEnum == currentStageEnum;

      if (isCompleted) {
        status = SessionStageStatus.completed;
      } else if (isActive) {
        status = SessionStageStatus.active;
      }

      return SessionStageModel(
        id: s.id,
        titleKey: s.titleKey,
        subtitleKey: s.subtitleKey,
        status: status,
        accentColor: s.accentColor,
        icon: s.icon,
        hasStartButton: status == SessionStageStatus.active,
        hasBadge: status == SessionStageStatus.active,
      );
    }).toList();
  }

  void _navigateToStage(
      BuildContext context, String stageId, String journeyType,
      {bool isTeaching = false, String? familyId}) {
    final prefix = journeyType == 'without_mentor' ? '/wm-' : '/';
    final routePath = '$prefix${stageId.replaceAll('_', '-')}';

    NavigationHelper.pushLessonRoute(
      context,
      isTeaching: isTeaching,
      routePath: routePath,
      familyId: familyId,
      isReview: isReview,
      lessonId: lessonId,
    );
  }

  String _getLocalizedString(AppLocalizations l10n, String key) {
    switch (key) {
      case 'todayStagePreCheckIn':
        return l10n.todayStagePreCheckIn;
      case 'todayStagePreCheckInSubtitle':
        return l10n.todayStagePreCheckInSubtitle;
      case 'todayStageCheckIn':
        return l10n.todayStageCheckIn;
      case 'todayStageCheckInSubtitle':
        return l10n.todayStageCheckInSubtitle;
      case 'todayStageConnect':
        return l10n.todayStageConnect;
      case 'todayStageConnectSubtitle':
        return l10n.todayStageConnectSubtitle;
      case 'todayStageDiscover':
        return l10n.todayStageDiscover;
      case 'todayStageDiscoverSubtitle':
        return l10n.todayStageDiscoverSubtitle;
      case 'todayStageChallenge':
        return l10n.todayStageChallenge;
      case 'todayStageChallengeSubtitle':
        return l10n.todayStageChallengeSubtitle;
      case 'todayStageAreYouThirsty':
        return l10n.todayStageAreYouThirsty;
      case 'todayStageAreYouThirstySubtitle':
        return l10n.todayStageAreYouThirstySubtitle;
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint(
        'TodayScreen received parameters: lessonId=$lessonId, week=$week, day=$day');

    final l10n = AppLocalizations.of(context)!;
    final userAsync = ref.watch(userProvider);
    final user = userAsync.value;

    final baseSession = ref.watch(activeLessonSessionProvider);
    final isReviewMode = baseSession.sessionType == LessonSessionType.review;

    ActiveLessonSession session = baseSession;

    if (session.userProgress != null) {
      debugPrint(
          'TodayScreen loaded session: lessonId=${session.userProgress!.currentLessonId}, week=${session.userProgress!.currentWeek}, day=${session.userProgress!.currentDay}');
    }

    // If navigation supplied specific week and day for teaching, override the active lesson.
    if (week != null && day != null && baseSession.isTeaching) {
      final mockUserProgress = UserProgressModel(
        uid: 'mentor-teaching',
        journeyType: 'with_mentor',
        currentWeek: week!,
        currentDay: day!,
        currentLessonId: lessonId ?? 'lesson_${week}_$day',
        completedWeeks: week! - 1,
        completedLessons: (week! - 1) * 5 + day! - 1,
        completionPercentage: 0.0,
        dayStreak: 0,
        totalMinutesSpent: 0,
        programCompleted: false,
      );
      session = ActiveLessonSession(
        userProgress: mockUserProgress,
        lessonProgress: null,
        controller: baseSession.controller,
        isTeaching: true,
        teachingFamilyId: baseSession.teachingFamilyId,
      );
    }

    final progress = session.userProgress;

    final profileAsync = ref.watch(profileProvider);
    final profile = profileAsync.value;

    final isTeaching = session.isTeaching;
    final teachingFamilyId = session.teachingFamilyId;

    final hasMentor = isTeaching ||
        (user?.journeyType == 'with_mentor' ||
            (user?.mentorId ?? '').isNotEmpty ||
            profile?.journeyType == 'with_mentor' ||
            progress?.journeyType == 'with_mentor');

    final journeyType = isTeaching
        ? 'with_mentor'
        : (hasMentor ? 'with_mentor' : 'without_mentor');
    final currentWeek = progress?.currentWeek ?? 1;
    final isProgramCompleted = progress?.programCompleted ?? false;

    final lessonProgress = session.lessonProgress;

    final currentStageEnum = lessonProgress?.currentStage ??
        (hasMentor ? LessonStage.preCheckin : LessonStage.checkIn);

    // Find the correct ID for the current stage enum
    String currentStageId = hasMentor ? 'pre_checkin' : 'check_in';
    switch (currentStageEnum) {
      case LessonStage.preCheckin:
        currentStageId = 'pre_checkin';
        break;
      case LessonStage.checkIn:
        currentStageId = 'check_in';
        break;
      case LessonStage.connect:
        currentStageId = 'connect';
        break;
      case LessonStage.discover:
        currentStageId = 'discover';
        break;
      case LessonStage.challenge:
        currentStageId = 'challenge';
        break;
      case LessonStage.stillThirsty:
        currentStageId = 'still_thirsty';
        break;
    }

    final dynamicStages = _buildDynamicStages(
      journeyType: journeyType,
      currentStageEnum: currentStageEnum,
      isProgramCompleted: isProgramCompleted,
      lessonProgress: lessonProgress,
    );

    final isLessonCompleted = lessonProgress?.completed ?? false;
    final totalStages = dynamicStages.length;
    final completedStagesCount = (isProgramCompleted || isLessonCompleted)
        ? totalStages
        : (lessonProgress?.completedStages ?? 0);

    final dynamicSession = TodaySessionModel(
      badgeTextKey: '',
      titleKey: '',
      descriptionKey: '',
      completedStages: completedStagesCount,
      totalStages: totalStages,
      stages: dynamicStages,
    );

    final badgeText = isProgramCompleted
        ? l10n.seasonProgressCompleted.toUpperCase()
        : 'WEEK $currentWeek — ${_getWeekTitle(currentWeek, l10n).toUpperCase()}';

    final lessonAsync = ref.watch(currentLessonProvider);

    return Scaffold(
      appBar: const DashboardHeader(),
      drawer: const AppDrawer(currentRoute: '/today'),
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

            final displayTitle = isProgramCompleted
                ? l10n.levelToolWeeklyCelebration
                : 'Day ${lesson.day} — ${lesson.lessonTitle}';

            final displayDesc = isProgramCompleted
                ? 'Congratulations! You have completed the 12-week Discipleship Journey.'
                : lesson.topic;

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 24.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Progress Card at the top
                    TodayProgressCard(
                      session: dynamicSession,
                      badgeText: badgeText,
                      title: displayTitle,
                      description: displayDesc,
                    ),
                    const SizedBox(height: 32),

                    // Stages List
                    ...dynamicStages.map((stage) {
                      return SessionStageCard(
                        stage: stage,
                        title: _getLocalizedString(l10n, stage.titleKey),
                        subtitle: _getLocalizedString(l10n, stage.subtitleKey),
                        startLabel: l10n.todayStageConnectStart,
                        nextUpLabel: l10n.todayStageConnectBadge,
                        onTap: () {
                          if (isProgramCompleted && !isReviewMode) return;
                          if (stage.status == SessionStageStatus.upcoming) {
                            return;
                          }
                          _navigateToStage(
                            context,
                            stage.id,
                            journeyType,
                            isTeaching: isTeaching,
                            familyId: teachingFamilyId,
                          );
                        },
                        isEnabled: isReviewMode,
                      );
                    }),
                    const SizedBox(height: 32),

                    // Continue Button
                    if (!isProgramCompleted && !isReviewMode)
                      ContinueSessionButton(
                        onPressed: () {
                          _navigateToStage(
                            context,
                            currentStageId,
                            journeyType,
                            isTeaching: isTeaching,
                            familyId: teachingFamilyId,
                          );
                        },
                      ),
                    const SizedBox(height: 32), // Bottom padding
                  ],
                ),
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text("Error: $error", textAlign: TextAlign.center),
                ),
                ElevatedButton(
                  onPressed: () => ref.invalidate(currentLessonProvider),
                  child: const Text("Retry"),
                )
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 2),
    );
  }
}
