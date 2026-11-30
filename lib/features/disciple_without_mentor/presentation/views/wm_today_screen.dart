import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/app_bottom_navigation.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../dashboard/presentation/widgets/app_drawer.dart';
import '../../../dashboard/presentation/widgets/dashboard_header.dart';
import 'package:indiscipleship/features/today/presentation/widgets/continue_session_button.dart';
import 'package:indiscipleship/features/today/presentation/widgets/session_stage_card.dart';
import 'package:indiscipleship/features/today/presentation/widgets/today_progress_card.dart';
import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';

import 'package:indiscipleship/features/today/data/models/today_session_model.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/core/navigation/navigation_helper.dart';


class WithoutMentorTodayScreen extends ConsumerWidget {
  final bool isReview;
  final String? lessonId;
  final int? week;
  final int? day;

  const WithoutMentorTodayScreen({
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

  String _getWeekDesc(int week, AppLocalizations l10n) {
    switch (week) {
      case 1:
        return l10n.week1Desc;
      case 2:
        return l10n.week2Desc;
      case 3:
        return l10n.week3Desc;
      case 4:
        return l10n.week4Desc;
      case 5:
        return l10n.week5Desc;
      case 6:
        return l10n.week6Desc;
      case 7:
        return l10n.week7Desc;
      case 8:
        return l10n.week8Desc;
      case 9:
        return l10n.week9Desc;
      case 10:
        return l10n.week10Desc;
      case 11:
        return l10n.week11Desc;
      case 12:
        return l10n.week12Desc;
      default:
        return '';
    }
  }

  String _getDayTitle(int day, AppLocalizations l10n) {
    switch (day) {
      case 1:
        return l10n.levelDay1Title;
      case 2:
        return l10n.levelDay2Title;
      case 3:
        return l10n.levelDay3Title;
      case 4:
        return l10n.levelDay4Title;
      case 5:
        return l10n.levelDay5Title;
      default:
        return 'Day $day';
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
          accentColor: Color(0xFF94A3B8),
          icon: Icons.check_circle_rounded,
        ),
      const SessionStageModel(
        id: 'check_in',
        titleKey: 'todayStageCheckIn',
        subtitleKey: 'todayStageCheckInSubtitle',
        status: SessionStageStatus.upcoming,
        accentColor: Color(0xFFF1C84B),
        icon: Icons.assignment_return_rounded,
      ),
      const SessionStageModel(
        id: 'connect',
        titleKey: 'todayStageConnect',
        subtitleKey: 'todayStageConnectSubtitle',
        status: SessionStageStatus.upcoming,
        accentColor: Color(0xFFFB923C),
        icon: Icons.hub_rounded,
      ),
      const SessionStageModel(
        id: 'discover',
        titleKey: 'todayStageDiscover',
        subtitleKey: 'todayStageDiscoverSubtitle',
        status: SessionStageStatus.upcoming,
        accentColor: Color(0xFFFDA4AF),
        icon: Icons.menu_book_rounded,
      ),
      const SessionStageModel(
        id: 'challenge',
        titleKey: 'todayStageChallenge',
        subtitleKey: 'todayStageChallengeSubtitle',
        status: SessionStageStatus.upcoming,
        accentColor: Color(0xFF4ADE80),
        icon: Icons.bolt_rounded,
      ),
      const SessionStageModel(
        id: 'still_thirsty',
        titleKey: 'todayStageAreYouThirsty',
        subtitleKey: 'todayStageAreYouThirstySubtitle',
        status: SessionStageStatus.upcoming,
        accentColor: Color(0xFF60A5FA),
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
      final isCompleted =
          stageEnum != null && (lessonProgress?.stages[stageEnum] ?? false);
      final isActive = stageEnum != null && stageEnum == currentStageEnum;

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
      BuildContext context, String stageId, String journeyType) {
    final prefix = journeyType == 'without_mentor' ? '/wm-' : '/';
    final routePath = '$prefix${stageId.replaceAll('_', '-')}';

    NavigationHelper.pushLessonRoute(
      context,
      isTeaching: false,
      routePath: routePath,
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
    final l10n = AppLocalizations.of(context)!;

    final session = ref.watch(activeLessonSessionProvider);
    final isReviewMode = session.sessionType == LessonSessionType.review;

    final progress = session.userProgress;
    final journeyType = 'without_mentor';
    final currentWeek = progress?.currentWeek ?? 1;
    final currentDay = progress?.currentDay ?? 1;
    final isProgramCompleted = progress?.programCompleted ?? false;

    final lessonProgress = session.lessonProgress;

    final currentStageEnum =
        lessonProgress?.currentStage ?? LessonStage.checkIn;

    // Find the correct ID for the current stage enum
    String currentStageId = 'check_in';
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

    final totalStages = 5;
    final completedStagesCount = isProgramCompleted
        ? totalStages
        : dynamicStages
            .where((s) => s.status == SessionStageStatus.completed)
            .length;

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

    final titleText = isProgramCompleted
        ? l10n.levelToolWeeklyCelebration
        : 'Day $currentDay – ${_getDayTitle(currentDay, l10n)}';

    final descText = isProgramCompleted
        ? 'Congratulations! You have completed the 12-week Discipleship Journey.'
        : _getWeekDesc(currentWeek, l10n);

    return Scaffold(
      appBar: const DashboardHeader(),
      drawer: const AppDrawer(currentRoute: '/wm-today'),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 24.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
             
                TodayProgressCard(
                  session: dynamicSession,
                  badgeText: badgeText,
                  title: titleText,
                  description: descText,
                ),
                const SizedBox(height: 32),
                ...dynamicStages.map((stage) {
                  return SessionStageCard(
                    stage: stage,
                    title: _getLocalizedString(l10n, stage.titleKey),
                    subtitle: _getLocalizedString(l10n, stage.subtitleKey),
                    startLabel: l10n.todayStageConnectStart,
                    nextUpLabel: l10n.todayStageConnectBadge,
                    onTap: () {
                      if (isProgramCompleted && !isReviewMode) return;
                      // Prevent skipping stages: only allow tapping active or completed
                      if (stage.status == SessionStageStatus.upcoming) return;
                      _navigateToStage(context, stage.id, journeyType);
                    },
                    isEnabled: false,
                  );
                }),
                const SizedBox(height: 32),
                if (!isProgramCompleted && !isReviewMode)
                  ContinueSessionButton(
                    onPressed: () {
                      _navigateToStage(context, currentStageId, journeyType);
                    },
                  ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 2),
    );
  }
}
