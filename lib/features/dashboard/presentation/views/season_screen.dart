import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/mentor/providers/teaching_providers.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';
import '../../../../l10n/app_localizations.dart';

import '../../../../common/widgets/app_bottom_navigation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/app_drawer.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import '../widgets/season_widgets.dart';
import '../../data/models/season_models.dart';

import 'package:indiscipleship/repositories/program_repository.dart';
import 'package:indiscipleship/core/navigation/navigation_helper.dart';

class SeasonScreen extends ConsumerStatefulWidget {
  const SeasonScreen({super.key});

  @override
  ConsumerState<SeasonScreen> createState() => _SeasonScreenState();
}

class _SeasonScreenState extends ConsumerState<SeasonScreen> {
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
    final programWeeksAsync = ref.watch(programWeeksProvider);
    final session = ref.watch(activeLessonSessionProvider);
    final progress = session.userProgress;

    final currentActiveWeek = progress?.currentWeek ?? 1;
    final currentActiveDay = progress?.currentDay ?? 1;

    final completedWeeksCount = progress?.completedWeeks ?? 0;
    final isProgramCompleted = progress?.programCompleted ?? false;
    final isStartingFirstWeek = progress != null &&
        !isProgramCompleted &&
        currentActiveWeek == 1 &&
        currentActiveDay == 1 &&
        progress.completedLessons == 0;

    return Scaffold(
      appBar: const DashboardHeader(),
      drawer: const AppDrawer(currentRoute: '/season'),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final theme = Theme.of(context);
            final isDesktopWeb = constraints.maxWidth >= 1024;
            final localization = AppLocalizations.of(context)!;

            String seasonTitle = localization.seasonTitle;
            if (session.isTeaching && session.teachingFamilyId != null) {
              final familyAsync = ref.watch(
                  elijahFamilyDetailsStreamProvider(session.teachingFamilyId!));
              final familyName = familyAsync.value?.familyName;
              if (familyName != null && familyName.isNotEmpty) {
                seasonTitle = "$familyName's Discipleship Journey";
              } else {
                seasonTitle = "Family's Discipleship Journey";
              }
            }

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
                  colors: [
                    theme.brightness == Brightness.dark
                        ? const Color(0xFF2C2514)
                        : const Color(0xFFFFFBEB),
                    theme.scaffoldBackgroundColor,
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
                                seasonTitle,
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
                          progress:
                              (completedWeeksCount / 12.0).clamp(0.0, 1.0),
                          completedWeeks: completedWeeksCount.clamp(0, 12),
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
                                  color: const Color(0xFFCBD5E1),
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
                      vertical: 16.0,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            final profile =
                                ref.read(userProfileStreamProvider).value;
                            final session =
                                ref.read(activeLessonSessionProvider);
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
                            backgroundColor: const Color(0xFFEAB308),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            isStartingFirstWeek
                                ? 'Start Week'
                                : localization.continueWeek,
                            style: GoogleFonts.manrope(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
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
      bottomNavigationBar:
          AppBottomNavigation(currentIndex: session.isTeaching ? 2 : 1),
    );
  }
}
