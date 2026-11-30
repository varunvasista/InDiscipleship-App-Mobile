import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';

class MentorFamilyProgressCard extends ConsumerWidget {
  final String familyId;

  const MentorFamilyProgressCard({
    super.key,
    required this.familyId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final progressAsync = ref.watch(
      familyActiveLessonProvider(familyId),
    );

    return Card(
      elevation: 0.3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: progressAsync.when(
          loading: () => const Center(
            child: LinearProgressIndicator(),
          ),
          error: (error, stackTrace) => Text(
            'Unable to load lesson progress',
            style: GoogleFonts.manrope(
              color: theme.colorScheme.error,
            ),
          ),
          data: (progress) {
            if (progress == null) {
              return Row(
                children: [
                  Icon(
                    Icons.menu_book_outlined,
                    color: theme.colorScheme.primary,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No lesson started yet',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              );
            }

            if (progress.programCompleted) {
              return Row(
                children: [
                  Icon(
                    Icons.task_alt_rounded,
                    color: theme.colorScheme.primary,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'All 12 weeks completed',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              );
            }

            return Row(
              children: [
                Expanded(
                  child: _ProgressItem(
                    icon: Icons.calendar_view_week_rounded,
                    title: 'Current Week',
                    value: 'Week ${progress.week}',
                  ),
                ),
                Container(
                  width: 1,
                  height: 36,
                  color: theme.colorScheme.outlineVariant,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _ProgressItem(
                    icon: Icons.today_rounded,
                    title: 'Current Day',
                    value: 'Day ${progress.day}',
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ProgressItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ProgressItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          icon,
          color: theme.colorScheme.primary,
          size: 24,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: GoogleFonts.manrope(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
