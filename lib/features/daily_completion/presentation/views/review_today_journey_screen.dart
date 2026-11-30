import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:indiscipleship/providers/lesson_provider.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';
import 'package:indiscipleship/repositories/journal_repository.dart';
import 'package:indiscipleship/models/lesson_model.dart';

class ReviewTodayJourneyScreen extends ConsumerWidget {
  final int? week;
  final int? day;

  const ReviewTodayJourneyScreen({super.key, this.week, this.day});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final lessons = ref.watch(lessonsProvider).value ?? const [];

    LessonModel? completedLesson;

    if (week != null && day != null) {
      for (final lesson in lessons) {
        if (lesson.week == week && lesson.day == day) {
          completedLesson = lesson;
          break;
        }
      }
    }
    final lessonTitle = completedLesson != null &&
            completedLesson.lessonTitle.isNotEmpty
        ? '${localization.weekDayFormat(week!, day!)} – ${completedLesson.lessonTitle}'
        : week != null && day != null
            ? localization.weekDayFormat(week!, day!)
            : localization.reviewJourneySummaryTitle;
    final progress = ref.watch(userProgressStreamProvider).value;
    // final verseText = completedLesson?.verseOfTheDay.trim() ?? '';
    final lessonProgressAsync = progress != null && week != null && day != null
        ? ref.watch(
            lessonProgressByIdStreamProvider((
              uid: progress.uid,
              lessonId: completedLesson?.lessonId ??
                  'week${week.toString().padLeft(2, '0')}_day${day.toString().padLeft(2, '0')}',
              journeyType: progress.journeyType,
            )),
          )
        : null;
    final reflectionKey = progress != null && week != null && day != null
        ? '${progress.uid}_${week}_${day}_daily_completion'
        : '';
    final reflectionAsync =
        ref.watch(journalDraftStreamProvider(reflectionKey));
  

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _navigateBack(context, ref);
      },
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          title: Text(
            localization.reviewJourneyHeader,
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
            onPressed: () => _navigateBack(context, ref),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding:
                const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSummaryCard(
                  context,
                  localization,
                  theme,
                  lessonTitle,
                  lessonProgressAsync?.value,
                ),
                const SizedBox(height: 24),
                _buildReflectionCard(
                  context,
                  localization,
                  theme,
                  reflectionAsync.value?.reflection ?? '',
                  isLoading: reflectionAsync.isLoading,
                  errorMessage: reflectionAsync.hasError
                      ? 'Could not load reflection: ${reflectionAsync.error}'
                      : null,
                ),
                const SizedBox(height: 24),
                // _buildVerseCard(
                //   context,
                //   localization,
                //   theme,
                //   verseText,
                // ),
                const SizedBox(height: 24),
                _buildAchievementCard(context, localization, theme),
                const SizedBox(height: 48),
                _buildBackButton(context, ref, localization),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateBack(BuildContext context, WidgetRef ref) {
    final pathSegments = GoRouterState.of(context).uri.pathSegments;
    if (pathSegments.length >= 2 && pathSegments[0] == 'mentor-teach-lesson') {
      context.go('/mentor-teach-lesson/${pathSegments[1]}/season');
      return;
    }

    final journeyType =
        ref.read(sharedPreferencesProvider).getString('journey_type');
    context.go(journeyType == 'without_mentor' ? '/wm-today' : '/today');
  }

  Widget _buildSummaryCard(
    BuildContext context,
    AppLocalizations localization,
    ThemeData theme,
    String lessonTitle,
    LessonProgressModel? lessonProgress,
  ) {
    final stages = [
      localization.dailyCompletionStagePreCheckIn,
      localization.dailyCompletionStageCheckIn,
      localization.dailyCompletionStageConnect,
      localization.dailyCompletionStageDiscover,
      localization.dailyCompletionStageChallenge,
      localization.dailyCompletionStageStillThirsty,
    ];
    final stageColors = [
      AppColors.preCheckInColor,
      AppColors.checkInColor,
      AppColors.connectColor,
      AppColors.discoverColor,
      AppColors.challengeColor,
      AppColors.stillThirstyColor,
    ];
    final stageKeys = [
      LessonStage.preCheckin,
      LessonStage.checkIn,
      LessonStage.connect,
      LessonStage.discover,
      LessonStage.challenge,
      LessonStage.stillThirsty,
    ];
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lessonTitle,
            style: GoogleFonts.manrope(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                localization.reviewJourneyStatusLabel,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryGold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  localization.reviewJourneyCompleted,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryGold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          Text(
            localization.reviewJourneyCompletedStagesLabel.toUpperCase(),
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = (constraints.maxWidth - 16) / 2;

              return Wrap(
                spacing: 16,
                runSpacing: 12,
                children: stages.asMap().entries.map((entry) {
                  final index = entry.key;
                  final stage = entry.value;
                  final isCompleted =
                      lessonProgress?.stages[stageKeys[index]] == true ||
                          (lessonProgress?.completedStages ?? 0) > index ||
                          lessonProgress?.completed == true;
                  final color = isCompleted
                      ? stageColors[index]
                      : theme.colorScheme.outlineVariant;

                  return SizedBox(
                    width: itemWidth,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color,
                          ),
                          child: Icon(
                            isCompleted
                                ? Icons.check
                                : Icons.radio_button_unchecked,
                            size: 14,
                            color: isCompleted
                                ? Colors.white
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            stage,
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isCompleted
                                  ? theme.colorScheme.onSurface
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReflectionCard(
    BuildContext context,
    AppLocalizations localization,
    ThemeData theme,
    String reflection, {
    required bool isLoading,
    String? errorMessage,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localization.reviewJourneyReflectionSection.toUpperCase(),
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            localization.dailyCompletionReflectionQuestion,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.3,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : Text(
                    errorMessage ??
                        (reflection.trim().isEmpty
                            ? 'No reflection saved for this lesson yet.'
                            : reflection),
                    style: GoogleFonts.manrope(
                      fontSize: 15,
                      color: theme.colorScheme.onSurface,
                      height: 1.5,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // Widget _buildVerseCard(
  //   BuildContext context,
  //   AppLocalizations localization,
  //   ThemeData theme,
  //   String verseText,
  // ) {
  //   return Container(
  //     padding: const EdgeInsets.all(24),
  //     decoration: BoxDecoration(
  //       color: theme.colorScheme.surface,
  //       borderRadius: BorderRadius.circular(24),
  //       border: Border.all(
  //         color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
  //       ),
  //       boxShadow: [
  //         BoxShadow(
  //           color: theme.colorScheme.shadow.withValues(alpha: 0.03),
  //           blurRadius: 10,
  //           offset: const Offset(0, 4),
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Text(
  //           localization.reviewJourneyVerseSection.toUpperCase(),
  //           style: GoogleFonts.manrope(
  //             fontSize: 12,
  //             fontWeight: FontWeight.w800,
  //             letterSpacing: 1.0,
  //             color: theme.colorScheme.onSurfaceVariant,
  //           ),
  //         ),
  //         const SizedBox(height: 16),
  //         Text(
  //           verseText.isEmpty
  //               ? 'No verse is available for this lesson.'
  //               : verseText,
  //           style: GoogleFonts.manrope(
  //             fontSize: 15,
  //             fontStyle: FontStyle.normal,
  //             color: theme.colorScheme.onSurface,
  //             height: 1.5,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildAchievementCard(
    BuildContext context,
    AppLocalizations localization,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryGold.withValues(alpha: 0.1),
            AppColors.primaryGold.withValues(alpha: 0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primaryGold.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localization.reviewJourneyAchievementSection.toUpperCase(),
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: AppColors.primaryGold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGold.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.workspace_premium,
                  color: AppColors.primaryGold,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  localization.dailyCompletionAchievementTitle,
                  style: GoogleFonts.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations localization,
  ) {
    return ElevatedButton(
      onPressed: () => _navigateBack(context, ref),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryGold,
        foregroundColor: AppColors.darkText,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
      ),
      child: Text(
        localization.reviewJourneyBackBtn,
        style: GoogleFonts.manrope(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
