import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/features/user_progress/data/models/lesson_completion_result.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/repositories/journal_repository.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';

class CompletionActions extends ConsumerWidget {
  final int? week;
  final int? day;

  const CompletionActions({super.key, this.week, this.day});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final session = ref.watch(activeLessonSessionProvider);
    final progress = session.userProgress;
    final reflectionOwnerUid = progress == null
        ? null
        : journalOwnerUid(
            progressUid: progress.uid,
            isTeaching: session.isTeaching,
            currentUsername: ref
                .watch(sharedPreferencesProvider)
                .getString('current_username'),
          );
    final reflection = progress == null || reflectionOwnerUid == null
        ? null
        : ref.watch(
            journalDraftStreamProvider(
              '${reflectionOwnerUid}_${week ?? progress.currentWeek}_${day ?? progress.currentDay}_daily_completion',
            ),
          );
    final hasSavedReflection =
        reflection?.value?.reflection.trim().isNotEmpty ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton(
          onPressed: hasSavedReflection
              ? () {
                  final extra = GoRouterState.of(context).extra;
                  bool justGraduated = false;
                  if (extra is LessonCompletionResult) {
                    justGraduated = extra.justGraduated;
                  }

                  if (justGraduated) {
                    context.go('/mentor-graduation');
                    return;
                  }
                  if (session.isTeaching && session.teachingFamilyId != null) {
                    context.go(
                        '/mentor-teach-lesson/${session.teachingFamilyId}/season');
                    return;
                  }

                  final journeyType = progress?.journeyType ?? 'without_mentor';
                  if (journeyType == 'without_mentor') {
                    context.go('/wm-season');
                  } else {
                    context.go('/season');
                  }
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGold,
            foregroundColor: AppColors.darkText,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: Text(
            localization.dailyCompletionContinueBtn,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ),
        if (!hasSavedReflection) ...[
          const SizedBox(height: 8),
          Text(
            'Save today\'s reflection before continuing.',
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 16),
        TextButton(
          onPressed: () {
            final reviewLocation =
                week != null && day != null ? '?week=$week&day=$day' : '';

            if (session.isTeaching && session.teachingFamilyId != null) {
              context.push(
                  '/mentor-teach-lesson/${session.teachingFamilyId}/review-journey$reviewLocation');
              return;
            }

            final journeyType = progress?.journeyType ?? 'without_mentor';
            if (journeyType == 'without_mentor') {
              context.push('/wm-review-today-journey$reviewLocation');
            } else {
              context.push('/review-journey$reviewLocation');
            }
          },
          style: TextButton.styleFrom(
            foregroundColor: theme.colorScheme.onSurfaceVariant,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(
            localization.dailyCompletionReviewBtn.toUpperCase(),
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
            ),
          ),
        ),
      ],
    );
  }
}
