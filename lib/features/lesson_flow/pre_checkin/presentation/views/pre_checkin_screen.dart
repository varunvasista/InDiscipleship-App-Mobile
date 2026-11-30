import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/navigation/navigation_helper.dart';

import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_app_bar.dart';
import '../../data/models/checklist_item_model.dart';
import '../widgets/journey_progress_header.dart';
import '../widgets/todays_lesson_card.dart';
import '../widgets/pre_session_challenge_card.dart';
import '../widgets/key_bible_verse_card.dart';
import '../widgets/prepare_your_heart_card.dart';
import '../widgets/bottom_actions_bar.dart';
import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/review_lesson_session_provider.dart';

import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/providers/lesson_provider.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_unavailable_view.dart';

class PreCheckInScreen extends ConsumerWidget {
  const PreCheckInScreen({super.key});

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
    final l10n = AppLocalizations.of(context)!;

    final lessonAsync = ref.watch(currentLessonProvider);

    return Scaffold(
      appBar: const LessonAppBar(),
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

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        JourneyProgressHeader(
                          headerText:
                              'WEEK ${lesson.week} — ${_getWeekTitle(lesson.week, l10n).toUpperCase()} | DAY ${lesson.day}',
                        ),
                        const SizedBox(height: 32),
                        TodaysLessonCard(
                          badgeText: l10n.preCheckInLessonBadge,
                          title: l10n.preCheckInLessonTitle,
                          description: l10n.preCheckInLessonDesc,
                        ),
                        const SizedBox(height: 24),
                        PreSessionChallengeCard(
                          title: l10n.preCheckInChallengeTitle,
                          description: l10n.preCheckInChallengeDesc,
                          items: const [
                            ChecklistItemModel(
                                id: '1',
                                contentKey:
                                    'Find a quiet place without distractions.'),
                            ChecklistItemModel(
                                id: '2',
                                contentKey:
                                    'Have your Bible ready (digital or physical).'),
                            ChecklistItemModel(
                                id: '3',
                                contentKey: 'Bring a journal or notebook.'),
                            ChecklistItemModel(
                                id: '4',
                                contentKey:
                                    'Take a deep breath and invite the Holy Spirit to guide your time.'),
                          ],
                        ),
                        const SizedBox(height: 24),
                        KeyBibleVerseCard(
                          title: l10n.preCheckInVerseTitle,
                          verseContent: (lesson.bibleVerse.isNotEmpty)
                              ? lesson.bibleVerse
                              : l10n.preCheckInVerseContent,
                        ),
                        const SizedBox(height: 24),
                        PrepareYourHeartCard(
                          title: l10n.preCheckInPrepareHeartTitle,
                          content1: l10n.preCheckInPrepareHeartContent1,
                          content2: l10n.preCheckInPrepareHeartContent2,
                          prayerTitle: l10n.preCheckInPrayerTitle,
                          prayerHint: l10n.preCheckInPrayerHint,
                        ),
                        BottomActionsBar(
                          continueText: l10n.preCheckInContinueBtn,
                          skipText: l10n.preCheckInSkipBtn,
                          onContinue: () async {
                            final queryParams =
                                GoRouterState.of(context).uri.queryParameters;

                            final isReview = ref
                                    .watch(activeLessonSessionProvider)
                                    .sessionType ==
                                LessonSessionType.review;

                            final lessonIdParam = queryParams['lessonId'];

                            final session = isReview && lessonIdParam != null
                                ? ref.read(
                                    reviewLessonSessionProvider(lessonIdParam))
                                : ref.read(activeLessonSessionProvider);
                            final progress = session.userProgress;
                            if (progress != null) {
                              await session.controller.completeStage(
                                uid: progress.uid,
                                lessonId: progress.currentLessonId,
                                stage: LessonStage.preCheckin,
                                week: progress.currentWeek,
                                day: progress.currentDay,
                                journeyType: progress.journeyType,
                              );
                            }
                            if (context.mounted) {
                              NavigationHelper.pushLessonRoute(
                                context,
                                isTeaching: session.isTeaching,
                                routePath: '/check-in',
                                familyId: session.teachingFamilyId,
                                isReview: session.sessionType ==
                                    LessonSessionType.review,
                                lessonId: session.userProgress?.currentLessonId,
                              );
                            }
                          },
                          onSkip: () {
                            final queryParams =
                                GoRouterState.of(context).uri.queryParameters;

                            final isReview = ref
                                    .watch(activeLessonSessionProvider)
                                    .sessionType ==
                                LessonSessionType.review;

                            final lessonIdParam = queryParams['lessonId'];

                            final session = isReview && lessonIdParam != null
                                ? ref.read(
                                    reviewLessonSessionProvider(lessonIdParam))
                                : ref.read(activeLessonSessionProvider);

                            if (context.mounted) {
                              NavigationHelper.pushLessonRoute(
                                context,
                                isTeaching: session.isTeaching,
                                routePath: '/check-in',
                                familyId: session.teachingFamilyId,
                                isReview: session.sessionType ==
                                    LessonSessionType.review,
                                lessonId: session.userProgress?.currentLessonId,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        ),
      ),
    );
  }
}
