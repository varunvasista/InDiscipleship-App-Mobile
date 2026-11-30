import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import '../../../../l10n/app_localizations.dart';

import '../../../../common/widgets/app_bottom_navigation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:indiscipleship/features/dashboard/presentation/widgets/app_drawer.dart';
import 'package:indiscipleship/features/dashboard/presentation/widgets/season_widgets.dart';

import 'package:indiscipleship/features/dashboard/data/models/season_models.dart';
import 'package:indiscipleship/repositories/program_repository.dart';
// import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
// import 'package:indiscipleship/features/mentor/providers/teaching_providers.dart';
// import 'package:indiscipleship/core/navigation/navigation_helper.dart';

// final _mockFlocks = [
//   const FlockModel(id: '1', nameKey: 'explorerGroup', memberCount: 6),
//   const FlockModel(id: '2', nameKey: 'adultDiscipleship', memberCount: 8),
// ];

// -----------------

class WithoutMentorSeasonScreen extends ConsumerStatefulWidget {
  const WithoutMentorSeasonScreen({super.key});

  @override
  ConsumerState<WithoutMentorSeasonScreen> createState() =>
      _WithoutMentorSeasonScreenState();
}

class _WithoutMentorSeasonScreenState
    extends ConsumerState<WithoutMentorSeasonScreen> {
  bool _isExpanded = false;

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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final programWeeksAsync = ref.watch(programWeeksProvider);
    final progressAsync = ref.watch(userProgressStreamProvider);
    final progress = progressAsync.value;

    final currentActiveWeek = progress?.currentWeek ?? 1;
    final currentActiveDay = progress?.currentDay ?? 1;

    final completedWeeksCount = progress?.completedWeeks ?? 0;
    // const canContinueWeek = false;
    final isProgramCompleted = progress?.programCompleted ?? false;

    return Scaffold(
      appBar: const DashboardHeader(),
      drawer: const AppDrawer(currentRoute: '/season'),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktopWeb = constraints.maxWidth >= 1024;
            final localization = AppLocalizations.of(context)!;

            final programWeeks = programWeeksAsync.value ?? [];

            final mockWeeks = List.generate(12, (index) {
              final weekNum = index + 1;
              final weekTitle = _getWeekTitle(weekNum, localization);

              final matches = programWeeks.where((pw) => pw.order == weekNum);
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

            int visibleCount = _isExpanded
                ? 12
                : (currentActiveWeek < 3 ? 3 : currentActiveWeek);
            if (visibleCount > 12) visibleCount = 12;
            final visibleWeeks = mockWeeks.take(visibleCount).toList();

            Widget scrollContent = Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: theme.brightness == Brightness.dark
                      ? [
                          theme.colorScheme.surface,
                          theme.colorScheme.surface,
                        ]
                      : [
                          const Color(
                              0xFFFFFBEB), // Very light yellow/cream at top
                          Colors.white, // Fading into white
                        ],
                  stops: [
                    0.0,
                    0.3,
                  ], // The gradient fades out quickly by 30% of the screen
                ),
              ),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 24.0,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // Title Section
                        Center(
                          child: Column(
                            children: [
                              Text(
                                localization.seasonTitle,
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
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Progress Summary Card
                        SeasonProgressCard(
                          progress: completedWeeksCount / 12.0,
                          completedWeeks: completedWeeksCount,
                          totalWeeks: 12,
                          hasStarted: (progress?.completedLessons ?? 0) > 0 ||
                              completedWeeksCount > 0,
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
                      delegate: SliverChildBuilderDelegate((context, index) {
                        return JourneyWeekItem(
                          week: visibleWeeks[index],
                          enableNavigation: visibleWeeks[index].isCurrent &&
                              !visibleWeeks[index].isCompleted,
                        );
                      }, childCount: visibleWeeks.length),
                    ),
                  ),

                  if (visibleCount < 12 || _isExpanded)
                    SliverPadding(
                      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
                      sliver: SliverToBoxAdapter(
                        child: Center(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _isExpanded = !_isExpanded;
                              });
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16.0, vertical: 8.0),
                              child: Text(
                                _isExpanded
                                    ? localization.viewLess
                                    : localization.viewAll,
                                style: GoogleFonts.manrope(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.outline,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 32.0,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // Bottom CTA
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: ElevatedButton(
                            onPressed: 
                            // canContinueWeek
                                // ? () {
                                // //     final session =
                                // //         ref.read(activeLessonSessionProvider);
                                // //     final familyId = session.isTeaching
                                // //         ? ref.read(
                                // //             teachingContextFamilyIdProvider)
                                // //         : null;
                                // //     NavigationHelper.goToToday(
                                // //       context,
                                // //       session.isTeaching
                                // //           ? 'mentor_teach'
                                // //           : 'without_mentor',
                                // //       familyId: familyId,
                                // //     );
                                //   }
                                // : 
                                null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.surfaceContainerHighest,
                              foregroundColor: theme.colorScheme.onSurfaceVariant,
                              disabledForegroundColor:
                                  theme.colorScheme.onSurfaceVariant,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text(
                              localization.continueWeek,
                              style: GoogleFonts.manrope(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32), // Bottom padding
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
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),
    );
  }
}
