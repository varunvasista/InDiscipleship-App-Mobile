import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/core/widgets/app_header.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/features/mentor/providers/mentor_providers.dart';
import 'package:indiscipleship/features/dashboard/data/models/season_models.dart';
import 'package:indiscipleship/features/mentor/domain/models/disciple_details_model.dart';
import 'package:indiscipleship/repositories/program_repository.dart';
import 'package:indiscipleship/features/dashboard/presentation/widgets/season_widgets.dart'
    show JourneyLegendRow;
import '../widgets/mentor_season_widgets.dart';

class MentorDiscipleTimelineScreen extends ConsumerWidget {
  final String discipleId;

  const MentorDiscipleTimelineScreen({super.key, required this.discipleId});

  String _getWeekTitle(int week, AppLocalizations l10n) {
    switch (week) {
      case 1:
        return l10n.week1Title;
      case 2:
        return l10n.week2Title;
      case 3:
        return l10n.week3Title;
      case 4:
        return l10n.week4Title;
      case 5:
        return l10n.week5Title;
      case 6:
        return l10n.week6Title;
      case 7:
        return l10n.week7Title;
      case 8:
        return l10n.week8Title;
      case 9:
        return l10n.week9Title;
      case 10:
        return l10n.week10Title;
      case 11:
        return l10n.week11Title;
      case 12:
        return l10n.week12Title;
      default:
        return 'Week $week';
    }
  }

  String _getWeekDesc(int week, AppLocalizations l10n) {
    switch (week) {
      case 1:
        return l10n.week1Desc;
      case 2:
        return l10n.week2Desc;
      case 3:
        return l10n.week3Desc;
      case 4:
        return l10n.week4Desc;
      case 5:
        return l10n.week5Desc;
      case 6:
        return l10n.week6Desc;
      case 7:
        return l10n.week7Desc;
      case 8:
        return l10n.week8Desc;
      case 9:
        return l10n.week9Desc;
      case 10:
        return l10n.week10Desc;
      case 11:
        return l10n.week11Desc;
      case 12:
        return l10n.week12Desc;
      default:
        return '';
    }
  }

  String _getWeekPurpose(int week, AppLocalizations l10n) {
    switch (week) {
      case 1:
        return l10n.week1Purpose;
      case 2:
        return l10n.week2Purpose;
      case 3:
        return l10n.week3Purpose;
      case 4:
        return l10n.week4Purpose;
      case 5:
        return l10n.week5Purpose;
      case 6:
        return l10n.week6Purpose;
      case 7:
        return l10n.week7Purpose;
      case 8:
        return l10n.week8Purpose;
      case 9:
        return l10n.week9Purpose;
      case 10:
        return l10n.week10Purpose;
      case 11:
        return l10n.week11Purpose;
      case 12:
        return l10n.week12Purpose;
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;

    // Auth & Security Check
    final profileAsync = ref.watch(profileProvider);
    final mentor = profileAsync.value;
    final discipleDetailsAsync = ref.watch(discipleDetailsProvider(discipleId));

    if (profileAsync.isLoading || discipleDetailsAsync.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final disciple = discipleDetailsAsync.value;

    if (mentor == null || disciple == null) {
      return const Scaffold(
        body: Center(child: Text("Unable to load disciple information.")),
      );
    }

    if (disciple.mentorId != mentor.uid || !disciple.mentorConnected) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              AppHeader(
                showBackButton: true,
                onBackPressed: () => context.pop(),
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Text(
                      "This disciple is not assigned to you.",
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Data Loading
    final programWeeksAsync = ref.watch(programWeeksProvider);
    final progressAsync = ref.watch(discipleProgressStreamProvider(discipleId));

    if (progressAsync.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final progress = progressAsync.value;
    if (progress == null) {
      return const Scaffold(
        body: Center(child: Text("Progress not found.")),
      );
    }

    final currentActiveWeek = progress.currentWeek;
    final currentActiveDay = progress.currentDay;
    final isProgramCompleted = progress.programCompleted;
    final completedWeeksCount =
        isProgramCompleted ? 12 : (currentActiveWeek - 1).clamp(0, 12);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              showBackButton: true,
              onBackPressed: () => context.pop(),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktopWeb = constraints.maxWidth >= 1024;
                  final programWeeks = programWeeksAsync.value ?? [];

                  final mockWeeks = List.generate(12, (index) {
                    final weekNum = index + 1;
                    final weekTitle = _getWeekTitle(weekNum, localization);

                    final matches =
                        programWeeks.where((pw) => pw.order == weekNum);
                    final match = matches.isNotEmpty ? matches.first : null;

                    final weekDesc = (match != null && match.title.isNotEmpty)
                        ? match.title
                        : _getWeekDesc(weekNum, localization);
                    final weekPurpose =
                        (match != null && match.description.isNotEmpty)
                            ? match.description
                            : _getWeekPurpose(weekNum, localization);

                    bool isCompleted = weekNum < currentActiveWeek;
                    bool isCurrent =
                        weekNum == currentActiveWeek && !isProgramCompleted;

                    // Mentor requirement: Allow mentors to open every week. Even locked weeks.
                    // So we pass isLocked = true to visually lock them, but they are still tappable.
                    bool isLocked =
                        weekNum > currentActiveWeek && !isProgramCompleted;

                    if (isProgramCompleted) {
                      isCompleted = true;
                      isCurrent = false;
                      isLocked = false;
                    }

                    double progressPercent = 0.0;
                    if (isCompleted) {
                      progressPercent = 1.0;
                    } else if (isCurrent) {
                      progressPercent = (currentActiveDay - 1) / 5.0;
                    }

                    return WeekJourneyModel(
                      weekNumber: weekNum,
                      title: weekTitle,
                      description: weekDesc,
                      purpose: weekPurpose,
                      isCompleted: isCompleted,
                      isCurrent: isCurrent,
                      isLocked: isLocked,
                      progressPercent: progressPercent,
                    );
                  });

                  Widget scrollContent = Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          theme.brightness == Brightness.dark
                              ? const Color(0xFF2C2514)
                              : const Color(0xFFFFFBEB),
                          theme.scaffoldBackgroundColor,
                        ],
                        stops: const [0.0, 0.3],
                      ),
                    ),
                    child: CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24.0, vertical: 24.0),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate([
                              // Mentor Specific Summary
                              _buildDiscipleSummary(context, disciple),
                              const SizedBox(height: 32),

                              // Title Section
                              Center(
                                child: Column(
                                  children: [
                                    Text(
                                      "${disciple.fullName.split(' ').first}'s Discipleship Journey",
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.manrope(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w900,
                                        color: theme.colorScheme.onSurface,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      localization.seasonSubtitle,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.manrope(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 32),

                              // Progress Summary Card
                              MentorJourneyStatusCard(
                                progress: completedWeeksCount / 12.0,
                                completedWeeks: completedWeeksCount,
                                totalWeeks: 12,
                              ),
                              const SizedBox(height: 24),
                              const JourneyLegendRow(),
                              const SizedBox(height: 32),
                            ]),
                          ),
                        ),

                        // Journey Stages List
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          sliver: SliverList(
                            delegate:
                                SliverChildBuilderDelegate((context, index) {
                              return MentorJourneyWeekItem(
                                week: mockWeeks[index],
                                onTap: () {
                                  context.push(
                                      '/mentor-disciple-level/$discipleId/${mockWeeks[index].weekNumber}');
                                },
                              );
                            }, childCount: mockWeeks.length),
                          ),
                        ),

                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24.0, vertical: 32.0),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate([
                              const SizedBox(height: 32),
                            ]),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (isDesktopWeb) {
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 600),
                        child: scrollContent,
                      ),
                    );
                  }

                  return scrollContent;
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscipleSummary(
      BuildContext context, DiscipleDetailsModel disciple) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            disciple.fullName,
            style: GoogleFonts.manrope(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem(
                  context, 'Current Week', 'Week ${disciple.currentWeek}'),
              _buildSummaryItem(
                  context, 'Current Day', 'Day ${disciple.currentDay}'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem(
                  context, 'Current Lesson', disciple.currentLesson ?? 'N/A'),
              _buildSummaryItem(context, 'Completion',
                  '${disciple.completionPercentage.toStringAsFixed(0)}%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
