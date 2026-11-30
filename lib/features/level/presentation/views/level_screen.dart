import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/app_bottom_navigation.dart';
import '../../../dashboard/presentation/widgets/app_drawer.dart';
import '../../../dashboard/presentation/widgets/dashboard_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/level_models.dart';
import '../widgets/daily_lesson_card.dart';
import '../widgets/launch_next_lesson_button.dart';
import '../widgets/level_hero_card.dart';
import '../widgets/weekly_progress_card.dart';
// import '../widgets/weekly_tool_card.dart';
import 'package:indiscipleship/providers/lesson_provider.dart';
import 'package:indiscipleship/models/lesson_model.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';

class LevelScreen extends ConsumerWidget {
  final int? week;

  const LevelScreen({super.key, this.week});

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    final session = ref.watch(activeLessonSessionProvider);
    final lessonsAsync = ref.watch(lessonsProvider);

    if (lessonsAsync.isLoading) {
      return Scaffold(
        appBar: const DashboardHeader(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (lessonsAsync.hasError) {
      return Scaffold(
        appBar: const DashboardHeader(),
        body: Center(child: Text(l10n.levelTitle)),
      );
    }

    final progress = session.userProgress;
    final allLessons = lessonsAsync.value ?? [];

    if (progress == null) {
      return Scaffold(
        appBar: const DashboardHeader(),
        body: const Center(child: Text("Progress not found.")),
      );
    }

    final profileAsync = ref.watch(profileProvider);
    final profile = profileAsync.value;
    if (profileAsync.isLoading) {
      return Scaffold(
        appBar: const DashboardHeader(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final journeyType = profile?.journeyType ?? progress.journeyType;

    final familyId = profile?.elijahFamilyId;
    final familyActiveAsync =
        !session.isTeaching && familyId != null && familyId.isNotEmpty
            ? ref.watch(familyActiveLessonProvider(familyId))
            : null;
    final completedLessonIdsAsync = !session.isTeaching
        ? ref.watch(completedLessonIdsStreamProvider(progress.uid))
        : null;
    if (familyActiveAsync?.isLoading == true ||
        completedLessonIdsAsync?.isLoading == true) {
      return Scaffold(
        appBar: const DashboardHeader(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (familyActiveAsync?.hasError == true ||
        completedLessonIdsAsync?.hasError == true) {
      return Scaffold(
        appBar: const DashboardHeader(),
        body: Center(
          child: Text(
            'Unable to load lesson progress. Please try again.',
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ),
      );
    }

    final completedLessonIds = completedLessonIdsAsync?.value ?? <String>{};
    final allLessonsCompleted = List.generate(60, (index) {
      final lessonIndex = index + 1;
      final lessonWeek = ((lessonIndex - 1) ~/ 5) + 1;
      final lessonDay = ((lessonIndex - 1) % 5) + 1;
      return 'week${lessonWeek.toString().padLeft(2, '0')}_day${lessonDay.toString().padLeft(2, '0')}';
    }).every(completedLessonIds.contains);
    final familyActiveLesson = familyActiveAsync?.value;
    final shouldReviewLiveFamilyLesson = !session.isTeaching &&
        profile?.isMentorControlled == true &&
        familyActiveLesson != null &&
        !familyActiveLesson.programCompleted &&
        completedLessonIds.contains(familyActiveLesson.lessonId);
    final isProgramCompleted = progress.journeyType == 'with_mentor'
        ? allLessonsCompleted
        : progress.programCompleted;
    var currentActiveWeek = progress.currentWeek;
    var currentDay = progress.currentDay;
    if (!session.isTeaching &&
        progress.journeyType == 'with_mentor' &&
        familyActiveLesson != null) {
      var nextIndex = (currentActiveWeek - 1) * 5 + currentDay;
      final familyActiveIndex =
          (familyActiveLesson.week - 1) * 5 + familyActiveLesson.day;
      while (nextIndex < familyActiveIndex &&
          completedLessonIds.contains(_lessonIdForIndex(nextIndex))) {
        nextIndex++;
      }
      currentActiveWeek = ((nextIndex - 1) ~/ 5) + 1;
      currentDay = ((nextIndex - 1) % 5) + 1;
    }

    final targetWeek = week ?? currentActiveWeek;
    final weekTitle = isProgramCompleted && week == null
        ? l10n.seasonProgressCompleted
        : _getWeekTitle(targetWeek, l10n);
    final weekSubtitle = isProgramCompleted && week == null
        ? 'Congratulations on completing your Discipleship Journey!'
        : 'Week $targetWeek of the Discipleship Journey';

    // Get weekly lessons dynamically from Firestore
    final weeklyLessons = allLessons.where((l) => l.week == targetWeek).toList()
      ..sort((a, b) => a.day.compareTo(b.day));
    LessonModel? heroLesson;
    for (final lesson in weeklyLessons) {
      if (lesson.day == currentDay) {
        heroLesson = lesson;
        break;
      }
    }
    heroLesson ??= weeklyLessons.isEmpty ? null : weeklyLessons.first;

    // Fallback if Firestore does not have weekly lessons loaded yet
    final dynamicLessons = List.generate(5, (index) {
      final dayNum = index + 1;
      LessonStatus status = LessonStatus.locked;
      if (isProgramCompleted ||
          targetWeek < currentActiveWeek ||
          completedLessonIds.contains(
            'week${targetWeek.toString().padLeft(2, '0')}_day${dayNum.toString().padLeft(2, '0')}',
          ) ||
          (targetWeek == currentActiveWeek && dayNum < currentDay)) {
        status = LessonStatus.completed;
      } else if (targetWeek == currentActiveWeek && dayNum == currentDay) {
        status = LessonStatus.active;
      }

      // Check if we have dynamic lesson matching this day
      final matchingLesson =
          weeklyLessons.where((l) => l.day == dayNum).toList();
      final titleText = matchingLesson.isNotEmpty &&
              matchingLesson.first.lessonTitle.isNotEmpty
          ? matchingLesson.first.lessonTitle
          : 'Day $dayNum Lesson'; // placeholder

      return LessonDayModel(
        id: 'week${targetWeek.toString().padLeft(2, '0')}_day${dayNum.toString().padLeft(2, '0')}',
        dayKey: 'levelDay$dayNum',
        titleKey: titleText, // Use lessonTitle
        status: status,
      );
    });

    final int completedLessonsInWeek = dynamicLessons
        .where((lesson) => lesson.status == LessonStatus.completed)
        .length;
    final progressPercent = completedLessonsInWeek / 5.0;

    void launchNextLesson() async {
      if (shouldReviewLiveFamilyLesson) {
        if (!context.mounted) return;
        final query = Uri(queryParameters: {
          'reviewMode': 'true',
          'lessonId': familyActiveLesson.lessonId,
        }).query;
        context.push('/today?$query');
        return;
      }

      if (!session.isTeaching &&
          profile?.isMentorControlled == true &&
          familyId != null &&
          familyId.isNotEmpty) {
        try {
          await ref
              .read(userProgressRepositoryProvider)
              .reconcileProgressToNextIncompleteLesson(
                familyId: familyId,
                discipleId: progress.uid,
              );
          ref.invalidate(userProgressStreamProvider);
          final updatedProgress =
              await ref.read(userProgressStreamProvider.future);
          if (updatedProgress.programCompleted) return;
        } catch (error) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    Text('Unable to open the next incomplete lesson: $error'),
              ),
            );
          }
          return;
        }
      }
      if (!context.mounted) return;
      final targetPath = session.isTeaching
          ? '/mentor-teach-lesson/${session.teachingFamilyId}/today?week=$currentActiveWeek&day=$currentDay'
          : journeyType == 'without_mentor'
              ? '/wm-today'
              : '/today';
      context.push(targetPath);
    }

    /*
    final weeklyTools = [
      WeeklyToolModel(
        id: 't1',
        titleKey: 'levelToolReflectionJournal',
        icon: Icons.book_rounded,
        iconBackgroundColor: const Color(0xFFF1C84B),
      ),
      WeeklyToolModel(
        id: 't2',
        titleKey: 'levelToolWeeklyCelebration',
        icon: Icons.celebration_rounded,
        iconBackgroundColor: const Color(0xFFFB923C),
      ),
      WeeklyToolModel(
        id: 't3',
        titleKey: 'levelToolTapInReflection',
        icon: Icons.touch_app_rounded,
        iconBackgroundColor: const Color(0xFFFDA4AF),
      ),
    ];
    */

    return Scaffold(
      appBar: const DashboardHeader(),
      drawer: const AppDrawer(currentRoute: '/journey-progress'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Text(
                weekTitle,
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                weekSubtitle,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 32),

              // Hero Card
              LevelHeroCard(
                title: l10n.levelHeroTitle(_getWeekTitle(targetWeek, l10n)),
                subtitle: l10n.levelHeroSubtitle,
                duration: '2:30',
                videoUrl: heroLesson?.chapterVideoLink ?? '',
                onPlayPressed: () {},
              ),
              const SizedBox(height: 32),

              // Weekly Progress
              WeeklyProgressCard(
                title: l10n.levelProgressTitle,
                progressText: l10n.levelProgressStatus(
                  completedLessonsInWeek.toString(),
                  '5',
                ),
                description: isProgramCompleted
                    ? l10n.amazingWorkFinishedAllLessons
                    : (progress.completedLessons == 0
                        ? l10n.letsBeginYourDiscipleshipJourneyComplete5Lessons
                        : l10n.youreDoingGreatCompleteMoreLessons(
                            5 - completedLessonsInWeek)),
                progressPercent: progressPercent,
              ),
              const SizedBox(height: 32),

              // Daily Lessons Section
              Text(
                l10n.levelDailyLessonsSection,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 16),
              ...dynamicLessons.map((lesson) {
                return DailyLessonCard(
                  lesson: lesson,
                  dayText: _getLocalizedDay(lesson.dayKey, l10n),
                  titleText: lesson.titleKey, // this is lessonTitle
                  statusText: _getLocalizedStatus(lesson.status, l10n),
                  isEnabled: lesson.status == LessonStatus.active,
                  onTap: launchNextLesson,
                );
              }),
              const SizedBox(height: 40),

              /*
              // Weekly Tools Section
              Text(
                l10n.levelWeeklyToolsSection,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 160,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: weeklyTools.map((tool) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: SizedBox(
                        width: 140,
                        child: WeeklyToolCard(
                          tool: tool,
                          titleText: _getLocalizedToolTitle(tool.titleKey, l10n),
                          onTap: () {},
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              */

              // Launch Button
              LaunchNextLessonButton(
                text: isProgramCompleted && !shouldReviewLiveFamilyLesson
                    ? l10n.seasonProgressCompleted
                    : l10n.levelLaunchNextLesson,
                onTap: isProgramCompleted && !shouldReviewLiveFamilyLesson
                    ? null
                    : launchNextLesson,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 2),
    );
  }

  String _getLocalizedDay(String key, AppLocalizations l10n) {
    switch (key) {
      case 'levelDay1':
        return l10n.levelDay1;
      case 'levelDay2':
        return l10n.levelDay2;
      case 'levelDay3':
        return l10n.levelDay3;
      case 'levelDay4':
        return l10n.levelDay4;
      case 'levelDay5':
        return l10n.levelDay5;
      default:
        return 'Day';
    }
  }

  String _getLocalizedStatus(LessonStatus status, AppLocalizations l10n) {
    switch (status) {
      case LessonStatus.completed:
        return l10n.levelLessonCompleted;
      case LessonStatus.active:
        return l10n.levelLessonActive;
      case LessonStatus.locked:
        return l10n.levelLessonLocked;
    }
  }

  String _lessonIdForIndex(int index) {
    final lessonWeek = ((index - 1) ~/ 5) + 1;
    final lessonDay = ((index - 1) % 5) + 1;
    return 'week${lessonWeek.toString().padLeft(2, '0')}_day${lessonDay.toString().padLeft(2, '0')}';
  }

  /*
  String _getLocalizedToolTitle(String key, AppLocalizations l10n) {
    switch (key) {
      case 'levelToolReflectionJournal':
        return l10n.levelToolReflectionJournal;
      case 'levelToolWeeklyCelebration':
        return l10n.levelToolWeeklyCelebration;
      case 'levelToolTapInReflection':
        return l10n.levelToolTapInReflection;
      default:
        return key;
    }
  }
  */
}
