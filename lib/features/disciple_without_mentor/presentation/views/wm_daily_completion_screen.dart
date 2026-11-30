import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/features/daily_completion/presentation/widgets/achievement_section.dart';
import 'package:indiscipleship/features/daily_completion/presentation/widgets/progress_summary_card.dart';
import 'package:indiscipleship/features/daily_completion/presentation/widgets/streak_card.dart';
import 'package:indiscipleship/features/daily_completion/presentation/widgets/reflection_card.dart';
import 'package:indiscipleship/features/daily_completion/presentation/widgets/completion_actions.dart';

class WithoutMentorDailyCompletionScreen extends StatelessWidget {
  final int? week;
  final int? day;

  const WithoutMentorDailyCompletionScreen({
    super.key,
    this.week,
    this.day,
  });

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24.0,
                40.0,
                24.0,
                120.0 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    localization.dailyCompletionHeader,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.manrope(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    localization.dailyCompletionSubtitle,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (week != null && day != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      localization.weekDayFormat(week!, day!),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 48),
                  const AchievementSection(),
                  const SizedBox(height: 40),
                  ProgressSummaryCard(),
                  const SizedBox(height: 24),
                  JourneyDayCard(
                    journeyDay: week != null && day != null
                        ? (week! - 1) * 5 + day!
                        : null,
                  ),
                  const SizedBox(height: 24),
                  ReflectionCard(week: week, day: day),
                  const SizedBox(height: 48),
                  CompletionActions(week: week, day: day),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
