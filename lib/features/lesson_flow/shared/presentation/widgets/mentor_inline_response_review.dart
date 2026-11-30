import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';

class MentorInlineResponseReview extends ConsumerWidget {
  final String section;
  final int index;

  const MentorInlineResponseReview({
    super.key,
    required this.section,
    required this.index,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final session = ref.watch(activeLessonSessionProvider);
    final familyId = session.teachingFamilyId;
    final progress = session.userProgress;
    final lessonId = progress?.currentLessonId;

    if (familyId == null || lessonId == null || !session.isTeaching) {
      return const SizedBox.shrink();
    }

    final membersAsync = ref.watch(elijahFamilyMembersProvider(familyId));

    return membersAsync.when(
      data: (members) {
        final disciples = members
            .where((m) =>
                m.role == 'disciple' &&
                m.mentorConnected &&
                m.elijahFamilyId == familyId)
            .toList();

        if (disciples.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: disciples.map<Widget>((disciple) {
            final progressStream = ref.watch(lessonProgressStreamProvider(
              '${disciple.uid}_${lessonId}_with_mentor',
            ));

            return progressStream.when(
              data: (discipleProgress) {
                String answer = '';
                if (discipleProgress != null) {
                  List<String> list;
                  if (section == 'connect') {
                    list = discipleProgress.connectAnswers;
                  } else if (section == 'discover') {
                    list = discipleProgress.discoverAnswers;
                  } else {
                    list = discipleProgress.challengeAnswers;
                  }
                  if (list.length > index) {
                    answer = list[index];
                  }
                }

                if (answer.trim().isEmpty) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.3)
                          : AppColors.primaryGold.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant
                            .withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          disciple.fullName,
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryGold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          answer,
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            );
          }).toList(),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
