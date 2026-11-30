import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/providers/lesson_provider.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/repositories/journal_repository.dart';
import 'package:indiscipleship/models/lesson_model.dart';

class WithoutMentorReviewTodayJourneyScreen extends ConsumerWidget {
  final int? week;
  final int? day;

  const WithoutMentorReviewTodayJourneyScreen({
    super.key,
    this.week,
    this.day,
  });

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
    final reflectionKey = progress != null && week != null && day != null
        ? '${progress.uid}_${week}_${day}_daily_completion'
        : '';
    final reflectionAsync = ref.watch(
      journalDraftStreamProvider(reflectionKey),
    );
    // final verseOfTheDay = completedLesson?.verseOfTheDay.trim() ?? '';

    return Scaffold(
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
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSummaryCard(context, localization, theme, lessonTitle),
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
              // _buildVerseCard(context, localization, theme, verseOfTheDay),
              const SizedBox(height: 24),
              _buildAchievementCard(context, localization, theme),
              const SizedBox(height: 48),
              _buildBackButton(context, localization),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    AppLocalizations localization,
    ThemeData theme,
    String lessonTitle,
  ) {
    final stages = [
      localization.dailyCompletionStageCheckIn,
      localization.dailyCompletionStageConnect,
      localization.dailyCompletionStageDiscover,
      localization.dailyCompletionStageChallenge,
      localization.dailyCompletionStageStillThirsty,
    ];
    final stageColors = [
    
      AppColors.checkInColor,
      AppColors.connectColor,
      AppColors.discoverColor,
      AppColors.challengeColor,
      AppColors.stillThirstyColor,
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
                  final color = stageColors[index];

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
                          child: const Icon(
                            Icons.check,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            stage,
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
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

  Widget _buildReflectionCard(BuildContext context,
      AppLocalizations localization, ThemeData theme, String reflection,
      {required bool isLoading, String? errorMessage}) {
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
            width: double.infinity,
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
  //   // String verseOfTheDay,
  // ) {
  //   return Container(
  //     width: double.infinity,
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
  //           verseOfTheDay,
  //           style: GoogleFonts.manrope(
  //             fontSize: 15,
  //             fontStyle: FontStyle.italic,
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

  Widget _buildBackButton(BuildContext context, AppLocalizations localization) {
    return ElevatedButton(
      onPressed: () => context.pop(),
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
