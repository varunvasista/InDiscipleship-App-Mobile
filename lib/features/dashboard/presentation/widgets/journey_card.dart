import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/providers/lesson_provider.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/core/navigation/navigation_helper.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/mentor/providers/teaching_providers.dart';

class JourneyCard extends ConsumerWidget {
  const JourneyCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

    final lessonAsync = ref.watch(currentLessonProvider);
    final lessonProgressAsync = ref.watch(currentLessonProgressStreamProvider);

    return LayoutBuilder(builder: (context, constraints) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2C2514) : const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: theme.colorScheme.primary.withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: lessonAsync.when(
          data: (lesson) {
            if (lesson == null) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          localization.todaysJourney.toUpperCase(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          softWrap: true,
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.primary,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Today's lesson isn't available yet. Please check back later.",
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              );
            }

            final progress = lessonProgressAsync.value;
            final completedStages = progress?.completedStages ?? 0;
            final totalStages =
                progress?.totalStages ?? 5; // Default to 5 if not available

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        localization.todaysJourney.toUpperCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        softWrap: true,
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.primary,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF4B3C2A)
                            : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Week ${lesson.week} • Day ${lesson.day}',
                        style: GoogleFonts.manrope(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  lesson.lessonTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                  style: GoogleFonts.manrope(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (lesson.topic.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    lesson.topic,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (lesson.bibleVerse.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    lesson.bibleVerse,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          final session = ref.read(activeLessonSessionProvider);
                          final profile = ref.read(profileProvider).value;
                          final journeyType = session.isTeaching
                              ? 'mentor_teach'
                              : (profile?.journeyType ?? 'with_mentor');
                          final familyId = session.isTeaching
                              ? ref.read(teachingContextFamilyIdProvider)
                              : null;

                          NavigationHelper.goToToday(context, journeyType,
                              familyId: familyId);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          ((ref
                                              .watch(userProgressStreamProvider)
                                              .value
                                              ?.completedLessons ??
                                          0) >
                                      0 ||
                                  completedStages > 0)
                              ? localization.resumeLesson
                              : localization.startJourney,
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF131A29),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Progress',
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurfaceVariant,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$completedStages / $totalStages stages',
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            );
          },
          loading: () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                  width: 100,
                  height: 16,
                  color: theme.colorScheme.surfaceContainerHighest),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                height: 24,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                height: 16,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
              const SizedBox(height: 8),
              Container(
                  width: 150,
                  height: 16,
                  color: theme.colorScheme.surfaceContainerHighest),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                height: 48,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ],
          ),
          error: (e, st) => Text(
            'Error loading journey',
            style: GoogleFonts.manrope(
                fontSize: 16, color: theme.colorScheme.error),
          ),
        ),
      );
    });
  }
}
