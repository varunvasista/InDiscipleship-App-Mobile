import 'package:flutter/material.dart';
import 'dart:developer' as developer;
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/progress_tracker.dart';
import 'package:indiscipleship/providers/lesson_provider.dart';

import 'package:indiscipleship/features/lesson_flow/still_thirsty/presentation/widgets/scripture_verse_card.dart';
import 'package:indiscipleship/features/lesson_flow/still_thirsty/presentation/widgets/deeper_reflection_card.dart';

import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_app_bar.dart';
import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_unavailable_view.dart';
import 'package:indiscipleship/features/user_progress/data/models/lesson_completion_result.dart';
import 'package:indiscipleship/repositories/journal_repository.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:indiscipleship/features/mentor/providers/teaching_providers.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';

class StillThirstyScreen extends ConsumerStatefulWidget {
  const StillThirstyScreen({super.key});

  @override
  ConsumerState<StillThirstyScreen> createState() => _StillThirstyScreenState();
}

class _StillThirstyScreenState extends ConsumerState<StillThirstyScreen> {
  final _reflectionKey = GlobalKey<DeeperReflectionCardState>();
  String? _selectedVerse;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor = theme.colorScheme.surface;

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

            final verses = lesson.stillThirsty.isEmpty
                ? [
                    localization.scriptureMatthew1624,
                    localization.scriptureMatthew281820,
                    localization.scriptureJohn1335,
                    localization.scriptureJohn158,
                  ]
                : lesson.stillThirsty;

            return Column(
              children: [
                const ProgressTracker(
                    activeStageIndex: 4), // Still Thirsty is 4
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 24.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hero Section
                        Center(
                          child: Column(
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color:
                                      Colors.lightBlue.withValues(alpha: 0.1),
                                ),
                                child: Icon(
                                  Icons.water_drop_outlined,
                                  color: Colors.lightBlue.shade300,
                                  size: 32,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                localization.stillThirstyTitle,
                                style: GoogleFonts.merriweather(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                localization.stillThirstySubtitle,
                                style: GoogleFonts.manrope(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Today's Scripture Section
                        _buildSectionTitle(localization.todayScripture, theme),
                        const SizedBox(height: 16),
                        ...verses.map((verse) {
                          return ScriptureVerseCard(
                            reference: verse,
                            isSelected: _selectedVerse == verse,
                            onTap: () => setState(() => _selectedVerse = verse),
                          );
                        }),
                        const SizedBox(height: 32),

                        // Deeper Reflection Section
                        _buildSectionTitle(
                            localization.deeperReflection, theme),
                        const SizedBox(height: 16),
                        DeeperReflectionCard(key: _reflectionKey),
                        const SizedBox(height: 40),
                        // Finish Session Button
                        _buildBottomAction(
                          context,
                          ref,
                          localization,
                          isDark,
                          backgroundColor,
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

  Widget _buildSectionTitle(String title, ThemeData theme) {
    return Text(
      title,
      style: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: theme.colorScheme.onSurfaceVariant,
        letterSpacing: 1.0,
      ),
    );
  }

  Widget _buildBottomAction(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations localization,
    bool isDark,
    Color backgroundColor,
  ) {
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider).value;
    final isMentorControlled = profile?.isMentorControlled ?? false;
    final session = ref.read(activeLessonSessionProvider);

    final bool isTeaching = session.isTeaching;
    final bool isCompleted = session.lessonProgress?.completed == true;

    final bool isDisabled = isMentorControlled && !isTeaching;

    String buttonText = localization.finishTodaysSession;
    if (isDisabled) {
      buttonText = isCompleted ? "Lesson Completed" : "Waiting for Mentor";
    } else if (isCompleted && !isTeaching) {
      // Wait, if it's not mentor controlled but already completed, is it disabled?
      // Usually if it's already completed they shouldn't finish again, but disciple flow might allow it or just let it through.
      // We'll leave the text as is if not mentor controlled for now, but handle mentor controlled strictly.
    }

    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: backgroundColor,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isDisabled
            ? null
            : () async {
                if (_reflectionKey.currentState?.value.trim().isNotEmpty !=
                    true) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter your deeper reflection.'),
                    ),
                  );
                  return;
                }
                if (session.userProgress == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Lesson progress is unavailable.'),
                    ),
                  );
                  return;
                }
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(
                    child: CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.primaryGold),
                    ),
                  ),
                );

                final progress = session.userProgress;
                final familyId = session.teachingFamilyId;
                final lessonId = progress!.currentLessonId;
                final week = progress.currentWeek;
                final day = progress.currentDay;
                final journeyType = progress.journeyType;
                final isTeaching = session.isTeaching;
                final isReview =
                    session.sessionType == LessonSessionType.review;
                final userProgressController =
                    ref.read(userProgressControllerProvider.notifier);
                final teachingState = isTeaching
                    ? ref.read(teachingLessonStateProvider.notifier)
                    : null;
                final journalRepository = ref.read(journalRepositoryProvider);
                final currentUsername = ref
                    .read(sharedPreferencesProvider)
                    .getString('current_username');

                LessonCompletionResult? completionResult;
                try {
                  final currentProfile = await ref.read(profileProvider.future);
                  final journalFamilyIdValue = journalFamilyId(
                    teachingFamilyId: familyId,
                    discipleFamilyId: currentProfile.elijahFamilyId,
                  );
                  if (journalRequiresFamilyScope(
                        isTeaching: isTeaching,
                        isMentorControlled: currentProfile.isMentorControlled,
                        journeyType: journeyType,
                      ) &&
                      journalFamilyIdValue == null) {
                    throw StateError('The connected family is unavailable.');
                  }
                  final familyName = journalFamilyIdValue == null
                      ? null
                      : ref
                          .read(elijahFamilyDetailsStreamProvider(
                              journalFamilyIdValue))
                          .value
                          ?.familyName;
                  final ownerUid = journalOwnerUid(
                    progressUid: progress.uid,
                    isTeaching: isTeaching,
                    currentUsername: currentUsername,
                  );
                  if (ownerUid == null) {
                    throw StateError('The journal owner is unavailable.');
                  }
                  if (_selectedVerse != null) {
                    await journalRepository.saveJournalDraft(
                      uid: ownerUid,
                      week: week,
                      day: day,
                      reflection: _selectedVerse!,
                      type: 'still_thirsty_verse',
                      familyId: journalFamilyIdValue,
                      familyName: familyName,
                    );
                  }
                  await _reflectionKey.currentState!.save(
                    ownerUid: ownerUid,
                    week: week,
                    day: day,
                    familyId: journalFamilyIdValue,
                    familyName: familyName,
                  );

                  if (isTeaching) {
                    teachingState!.completeStage(LessonStage.stillThirsty);
                    completionResult = const LessonCompletionResult(
                      lessonCompleted: false,
                      justGraduated: false,
                    );
                  } else if (!isReview) {
                    completionResult =
                        await userProgressController.completeStage(
                      uid: progress.uid,
                      lessonId: lessonId,
                      stage: LessonStage.stillThirsty,
                      week: week,
                      day: day,
                      journeyType: journeyType,
                      isMentorControlled: isMentorControlled,
                    );
                  } else {
                    completionResult = const LessonCompletionResult(
                      lessonCompleted: true,
                      justGraduated: false,
                    );
                  }
                } catch (e, st) {
                  developer.log('Failed to save Still Thirsty responses',
                      error: e, stackTrace: st);
                  if (context.mounted) {
                    Navigator.of(context, rootNavigator: true).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Could not save your responses: $e'),
                      ),
                    );
                  }
                  return;
                }
                if (!context.mounted) return;

                if (isTeaching && familyId != null) {
                  try {
                    final actualMentorUid =
                        (await ref.read(profileProvider.future)).uid;
                    await ref
                        .read(activeLessonSessionProvider)
                        .controller
                        .completeMentorLedLesson(
                          familyId: familyId,
                          mentorUid: actualMentorUid,
                          lessonId: lessonId,
                          week: week,
                          day: day,
                        );
                  } catch (error, stackTrace) {
                    developer.log(
                      'Failed to complete mentor-led lesson',
                      error: error,
                      stackTrace: stackTrace,
                    );
                    if (context.mounted) {
                      Navigator.of(context, rootNavigator: true).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Could not finish the session: $error'),
                        ),
                      );
                    }
                    return;
                  }
                }
                if (!context.mounted) return;

                Navigator.of(context, rootNavigator: true).pop();
                if (isTeaching) {
                  final completionPath = familyId == null
                      ? '/daily-completion'
                      : '/mentor-teach-lesson/$familyId/daily-completion';
                  final routeParameters = <String, String>{
                    'week': '$week',
                    'day': '$day',
                  };
                  final currentParameters =
                      GoRouterState.of(context).uri.queryParameters;
                  if (currentParameters['specialSessionId'] != null) {
                    for (final key in const [
                      'specialSessionId',
                      'discipleId',
                      'lessonId',
                      'week',
                      'day',
                    ]) {
                      final value = currentParameters[key];
                      if (value != null) routeParameters[key] = value;
                    }
                  }
                  context.push(
                    '$completionPath?${Uri(queryParameters: routeParameters).query}',
                    extra: completionResult,
                  );
                } else {
                  final prefix = journeyType == 'without_mentor' ? '/wm-' : '/';
                  context.push(
                      '$prefix'
                      'daily-completion?week=$week&day=$day',
                      extra: completionResult);
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: isDisabled
              ? theme.colorScheme.surfaceContainerHighest
              : AppColors.primaryGold,
          foregroundColor: isDisabled
              ? theme.colorScheme.onSurfaceVariant
              : theme.colorScheme.onPrimary,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              buttonText,
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (!isDisabled) ...[
              const SizedBox(width: 8),
              const Icon(Icons.check_circle_outline, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}
