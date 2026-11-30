import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import '../../providers/mentor_providers.dart';

class MentorJourneySummaryCard extends ConsumerWidget {
  const MentorJourneySummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context)!;
    final summaryAsync = ref.watch(mentorJourneySummaryProvider);
    final summary =
        summaryAsync.asData?.value ?? const MentorJourneySummaryModel();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ??
            Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(
            0xFFFDE68A,
          ).withValues(alpha: 0.3), // Faint warm border
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localization.journeySummaryTitle.toUpperCase(),
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
              color: Theme.of(context)
                  .colorScheme
                  .onSurfaceVariant, // Grey-blue color
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildStatBox(
                  context,
                  '${summary.weeksCompleted > 0 ? summary.weeksCompleted : 12}',
                  localization.weeksCompleted),
              const SizedBox(width: 12),
              _buildStatBox(context, '${summary.disciplesMentored}',
                  localization.disciplesMentored),
              const SizedBox(width: 12),
              _buildStatBox(context, '${summary.familyCount}',
                  localization.familiesConnected),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(BuildContext context, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 8.0),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFFFACC15).withValues(alpha: 0.1)
              : const Color(0xFFFFFBEB), // Very light yellow/beige
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.manrope(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: const Color(0xFFFACC15), // Yellow/gold
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 13,
                height: 1.3,
                fontWeight: FontWeight.w500,
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant, // Slate dark
              ),
            ),
          ],
        ),
      ),
    );
  }
}
