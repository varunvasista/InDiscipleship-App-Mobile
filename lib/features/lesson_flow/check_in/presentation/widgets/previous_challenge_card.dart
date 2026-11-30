import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/features/lesson_flow/check_in/providers/attendance_notifier.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';
import 'package:indiscipleship/features/mentor/providers/teaching_providers.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

class PreviousChallengeCard extends ConsumerWidget {
  const PreviousChallengeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final session = ref.watch(activeLessonSessionProvider);
    final attendanceState = ref.watch(attendanceNotifierProvider);
    final challengeSelections = attendanceState.challengeSelections;

    if (!session.isTeaching ||
        session.teachingFamilyId == null ||
        session.userProgress == null) {
      return const SizedBox.shrink();
    }

    final familyId = session.teachingFamilyId!;
    final specialDiscipleId = ref.watch(teachingSpecialDiscipleIdProvider);
    final membersAsync = ref.watch(elijahFamilyMembersProvider(familyId));

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark
            ? theme.colorScheme.surfaceContainerHighest
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: membersAsync.when(
        data: (members) {
          final allDisciples = members
              .where(
                (member) =>
                    member.role == 'disciple' &&
                    member.mentorConnected &&
                    member.elijahFamilyId == familyId,
              )
              .toList();
          final disciples = specialDiscipleId == null
              ? allDisciples
              : allDisciples
                  .where((member) => member.uid == specialDiscipleId)
                  .toList();

          if (disciples.isEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localization.prevChallengeFollowUpTitle,
                  style: GoogleFonts.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'No disciples have been assigned to this Elijah Family.',
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localization.prevChallengeFollowUpTitle,
                style: GoogleFonts.manrope(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 24),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: disciples.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final member = disciples[index];
                  final bool? selected = challengeSelections[member.uid];

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 1,
                        child: Text(
                          member.fullName,
                          style: GoogleFonts.manrope(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 3,
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildChip(
                              text: localization.prevChallengeCompleted,
                              isSelected: selected == true,
                              selectedColor: AppColors.primaryGold,
                              selectedTextColor: Colors.black,
                              onTap: () => ref
                                  .read(attendanceNotifierProvider.notifier)
                                  .setPreviousChallenge(member.uid, true),
                              theme: theme,
                              isDark: isDark,
                            ),
                            _buildChip(
                              text: localization.prevChallengeNotCompleted,
                              isSelected: selected == false,
                              selectedColor: isDark
                                  ? Colors.red.withValues(alpha: 0.2)
                                  : Colors.red.shade50,
                              selectedTextColor: isDark
                                  ? Colors.red.shade300
                                  : Colors.red.shade700,
                              onTap: () => ref
                                  .read(attendanceNotifierProvider.notifier)
                                  .setPreviousChallenge(member.uid, false),
                              theme: theme,
                              isDark: isDark,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Text('Error loading members: $error'),
      ),
    );
  }

  Widget _buildChip({
    required String text,
    required bool isSelected,
    required Color selectedColor,
    required Color selectedTextColor,
    required VoidCallback onTap,
    required ThemeData theme,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? selectedColor
              : (isDark ? theme.colorScheme.surface : Colors.grey.shade100),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? selectedColor
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected
                ? selectedTextColor
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
