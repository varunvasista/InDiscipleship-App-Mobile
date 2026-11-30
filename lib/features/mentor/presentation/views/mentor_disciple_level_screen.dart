import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/core/widgets/app_header.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/features/mentor/providers/mentor_providers.dart';
import 'package:indiscipleship/providers/lesson_provider.dart';
import 'package:indiscipleship/features/level/data/models/level_models.dart';
import '../widgets/mentor_season_widgets.dart';

class MentorDiscipleLevelScreen extends ConsumerWidget {
  final String discipleId;
  final int week;

  const MentorDiscipleLevelScreen(
      {super.key, required this.discipleId, required this.week});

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

    // Auth & Security Check
    final profileAsync = ref.watch(profileProvider);
    final mentor = profileAsync.value;
    final discipleDetailsAsync = ref.watch(discipleDetailsProvider(discipleId));

    if (profileAsync.isLoading || discipleDetailsAsync.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final disciple = discipleDetailsAsync.value;

    if (mentor == null || disciple == null) {
      return const Scaffold(
        body: Center(child: Text("Unable to load disciple information.")),
      );
    }

    if (disciple.mentorId != mentor.uid || !disciple.mentorConnected) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              AppHeader(
                showBackButton: true,
                onBackPressed: () => context.pop(),
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Text(
                      "This disciple is not assigned to you.",
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final progressAsync = ref.watch(discipleProgressStreamProvider(discipleId));
    final lessonsAsync = ref.watch(lessonsProvider);

    if (progressAsync.isLoading || lessonsAsync.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (progressAsync.hasError || lessonsAsync.hasError) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              AppHeader(
                showBackButton: true,
                onBackPressed: () => context.pop(),
              ),
              Expanded(
                child: Center(child: Text(l10n.levelTitle)),
              ),
            ],
          ),
        ),
      );
    }

    final progress = progressAsync.value;
    final allLessons = lessonsAsync.value ?? [];

    if (progress == null) {
      return const Scaffold(
        body: Center(child: Text("Progress not found.")),
      );
    }

    final currentWeek = progress.currentWeek;
    final currentDay = progress.currentDay;
    final isProgramCompleted = progress.programCompleted;

    // For the mentor view, they are viewing a specific week that could be locked or completed or current
    // We adjust status logic to reflect what it would be for THAT week based on overall progress
    final bool isViewingPastWeek = week < currentWeek || isProgramCompleted;
    final bool isViewingCurrentWeek =
        week == currentWeek && !isProgramCompleted;

    final weekTitle = _getWeekTitle(week, l10n);
    final weekSubtitle = 'Week $week of the Discipleship Journey';

    // Get weekly lessons dynamically from Firestore
    final weeklyLessons = allLessons.where((l) => l.week == week).toList()
      ..sort((a, b) => a.day.compareTo(b.day));

    // Resolve daily status
    final dynamicLessons = List.generate(5, (index) {
      final dayNum = index + 1;
      LessonStatus status = LessonStatus.locked;

      if (isViewingPastWeek) {
        status = LessonStatus.completed;
      } else if (isViewingCurrentWeek) {
        if (dayNum < currentDay) {
          status = LessonStatus.completed;
        } else if (dayNum == currentDay) {
          status = LessonStatus.active;
        } else {
          status = LessonStatus.locked;
        }
      } else {
        // Future week
        status = LessonStatus.locked;
      }

      final matchingLesson =
          weeklyLessons.where((l) => l.day == dayNum).toList();
      final titleText = matchingLesson.isNotEmpty &&
              matchingLesson.first.lessonTitle.isNotEmpty
          ? matchingLesson.first.lessonTitle
          : 'Day $dayNum Lesson';

      return LessonDayModel(
        id: 'week${week.toString().padLeft(2, '0')}_day${dayNum.toString().padLeft(2, '0')}',
        dayKey: 'levelDay$dayNum',
        titleKey: titleText,
        status: status,
      );
    });

    int completedLessonsInWeek = 0;
    if (isViewingPastWeek) {
      completedLessonsInWeek = 5;
    } else if (isViewingCurrentWeek) {
      // Use currentDay to determine completed lessons accurately
      // For example, if currentDay is 2, they have completed Day 1 (1 lesson).
      // We also verify against completedLessons in case they just finished Day 5 and are waiting for the next week.
      completedLessonsInWeek = (currentDay - 1).clamp(0, 5);
      if (completedLessonsInWeek == 4 &&
          progress.completedLessons % 5 == 0 &&
          progress.completedLessons > 0) {
        completedLessonsInWeek = 5;
      }
    }

    final progressPercent = completedLessonsInWeek / 5.0;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              showBackButton: true,
              onBackPressed: () => context.pop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24.0, vertical: 20.0),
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

                    // Weekly Progress
                    MentorWeeklyProgressCard(
                      title: l10n.levelProgressTitle,
                      progressText: l10n.levelProgressStatus(
                        completedLessonsInWeek.toString(),
                        '5',
                      ),
                      description: isViewingPastWeek
                          ? 'Disciple has finished all lessons for this week.'
                          : "Disciple has completed $completedLessonsInWeek lessons this week.",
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
                      return MentorDailyLessonCard(
                        lesson: lesson,
                        dayText: _getLocalizedDay(lesson.dayKey, l10n),
                        titleText: lesson.titleKey,
                      );
                    }),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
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
}
