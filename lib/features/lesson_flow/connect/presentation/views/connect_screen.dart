import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/core/navigation/navigation_helper.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/progress_tracker.dart';
import 'package:indiscipleship/features/lesson_flow/connect/presentation/widgets/connect_hero_section.dart';
import 'package:indiscipleship/features/lesson_flow/connect/presentation/widgets/discussion_prompt_card.dart';
import 'package:indiscipleship/features/lesson_flow/connect/presentation/widgets/discuss_together_section.dart';
import 'package:indiscipleship/features/lesson_flow/connect/presentation/widgets/mentor_notes_card.dart';
import 'package:indiscipleship/providers/lesson_provider.dart';
import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/review_lesson_session_provider.dart';

import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_app_bar.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_unavailable_view.dart';

class ConnectScreen extends ConsumerStatefulWidget {
  const ConnectScreen({super.key});

  @override
  ConsumerState<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends ConsumerState<ConnectScreen> {
  final _notesKey = GlobalKey<MentorNotesCardState>();

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final lessonAsync = ref.watch(currentLessonProvider);
    final isTeaching = ref.watch(activeLessonSessionProvider).isTeaching;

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
                const ProgressTracker(activeStageIndex: 1), // 1 is Connect
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        ConnectHeroSection(
                          subtitle: localization.connectSubtitle.replaceFirst(
                            'you',
                            'mentor',
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Column(
                            children: [
                              const SizedBox(height: 32),
                              const DiscussionPromptCard(),
                              const SizedBox(height: 32),
                              DiscussTogetherSection(
                                questions: lesson.connect.isEmpty
                                    ? [
                                        localization.connectQuestion1,
                                        localization.connectQuestion2,
                                        localization.connectQuestion3,
                                      ]
                                    : lesson.connect,
                              ),
                              const SizedBox(height: 32),
                              MentorNotesCard(
                                key: _notesKey,
                                title: isTeaching
                                    ? localization.mentorNotes
                                    : localization.yourNotesTitle,
                              ),
                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                        _buildBottomActions(
                          context,
                          ref,
                          localization,
                          isDark,
                          isTeaching,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Error loading lesson"),
                ElevatedButton(
                  onPressed: () => ref.invalidate(currentLessonProvider),
                  child: const Text("Retry"),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActions(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations localization,
    bool isDark,
    bool isTeaching,
  ) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => context.pop(),
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.onSurface,
                side: BorderSide(
                  color: Theme.of(
                    context,
                  ).colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: Text(
                '← ${localization.backToCheckIn}',
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: () async {
                if (_notesKey.currentState?.value.trim().isNotEmpty != true) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isTeaching
                            ? 'Please enter your Mentor notes.'
                            : 'Please enter your notes before continuing.',
                      ),
                    ),
                  );
                  return;
                }
                final queryParams =
                    GoRouterState.of(context).uri.queryParameters;

                final isReview =
                    ref.watch(activeLessonSessionProvider).sessionType ==
                        LessonSessionType.review;

                final lessonIdParam = queryParams['lessonId'];

                final session = isReview && lessonIdParam != null
                    ? ref.read(reviewLessonSessionProvider(lessonIdParam))
                    : ref.read(activeLessonSessionProvider);
                final progress = session.userProgress;
                try {
                  await _notesKey.currentState!.save();
                  if (progress != null) {
                    await session.controller.completeStage(
                      uid: progress.uid,
                      lessonId: progress.currentLessonId,
                      stage: LessonStage.connect,
                      week: progress.currentWeek,
                      day: progress.currentDay,
                      journeyType: progress.journeyType,
                    );
                  }
                } catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('Could not save Connect notes: $error')),
                    );
                  }
                  return;
                }
                if (context.mounted) {
                  final prefix =
                      progress?.journeyType == 'without_mentor' ? '/wm-' : '/';
                  String routePath = '${prefix}discover';

                  NavigationHelper.pushLessonRoute(
                    context,
                    isTeaching: session.isTeaching,
                    routePath: routePath,
                    familyId: session.teachingFamilyId,
                    isReview: session.sessionType == LessonSessionType.review,
                    lessonId: session.userProgress?.currentLessonId,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGold,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                elevation: 0,
              ),
              child: Text(
                '${localization.goToDiscover} →',
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
