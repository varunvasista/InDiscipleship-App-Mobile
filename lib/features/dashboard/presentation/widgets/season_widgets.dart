import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import '../../data/models/season_models.dart';

import 'package:indiscipleship/core/navigation/navigation_helper.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/mentor/providers/teaching_providers.dart';

class SeasonProgressCard extends ConsumerWidget {
  final double progress;
  final int completedWeeks;
  final int totalWeeks;
  final bool hasStarted;

  const SeasonProgressCard({
    super.key,
    required this.progress,
    required this.completedWeeks,
    required this.totalWeeks,
    this.hasStarted = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;

    String titleText;
    String subtitleText;

    if (!hasStarted && completedWeeks == 0) {
      titleText = localization.journeyNotStarted;
      subtitleText = localization.letsBeginYourDiscipleshipJourney;
    } else if (completedWeeks >= totalWeeks) {
      titleText = localization.journeyCompleted;
      subtitleText =
          localization.congratulationsOnCompletingYourDiscipleshipJourney;
    } else {
      titleText = localization.weekInProgress(completedWeeks + 1);
      subtitleText = localization.keepGrowingInYourDiscipleshipJourney;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant,
        ), // Very subtle light gray border
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Circular Progress Indicator
              SizedBox(
                width: 72,
                height: 72,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: completedWeeks / totalWeeks,
                      strokeWidth: 6,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFFEAB308),
                      ), // Yellow/Gold
                    ),
                    Center(
                      child: Text(
                        '$completedWeeks/$totalWeeks',
                        style: GoogleFonts.manrope(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              // Texts
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localization.currentStatus,
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurfaceVariant,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      titleText,
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitleText,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFEAB308), // Yellow/Gold
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


class JourneyLegendRow extends StatelessWidget {
  const JourneyLegendRow({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Wrap(
        spacing: 16,
        runSpacing: 10,
        alignment: WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _buildLegendItem(const Color(0xFFEAB308), localization.checkIn),
          _buildLegendItem(const Color(0xFFF97316), localization.connect),
          _buildLegendItem(const Color(0xFFF43F5E), localization.discover),
          _buildLegendItem(const Color(0xFF22C55E), localization.challenge),
          _buildLegendItem(const Color(0xFF3B82F6), localization.thirsty),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF64748B),
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}


class JourneyWeekItem extends ConsumerWidget {
  final WeekJourneyModel week;
  final bool enableNavigation;

  const JourneyWeekItem({
    super.key,
    required this.week,
    this.enableNavigation = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    final bool isCompleted = week.isCompleted;
    final bool isActive = week.isCurrent;
    final bool isLocked = week.isLocked;
    final int completedSteps = (week.progressPercent * 5).round().clamp(0, 5);

    Widget cardContent;

    if (isLocked) {
      cardContent = Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${localization.weekStr.toUpperCase()} ${week.weekNumber}',
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      week.title,
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Tooltip(
                      message: week.description,
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      textStyle: GoogleFonts.manrope(
                        fontSize: 14,
                        color: Colors.white,
                      ),
                      child: GestureDetector(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                            ),
                            builder: (context) => JourneyInfoDialog(
                              title: week.title,
                              description: week.description,
                              purpose: week.purpose,
                              weekNumber: week.weekNumber,
                            ),
                          );
                        },
                        child: const Icon(
                          Icons.info_outline,
                          color: Color(0xFFCBD5E1),
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Icon(
              Icons.lock_outline_rounded,
              color: theme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      );
    } else {
      // Active or Completed styling
      final borderColor = const Color(0xFFEAB308);

      cardContent = Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: theme.cardTheme.color ?? theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: isActive
              ? Border.all(color: borderColor, width: 1.5)
              : Border.all(color: Colors.transparent),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: borderColor.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: theme.colorScheme.shadow.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: borderColor, width: 4)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isActive
                                ? localization.currentlyActive
                                : '${localization.weekStr.toUpperCase()} ${week.weekNumber}',
                            style: GoogleFonts.manrope(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFFEAB308),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  week.title,
                                  style: GoogleFonts.manrope(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Tooltip(
                                message: week.description,
                                padding: const EdgeInsets.all(12),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                textStyle: GoogleFonts.manrope(
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                                child: GestureDetector(
                                  onTap: () {
                                    showModalBottomSheet(
                                      context: context,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(24),
                                        ),
                                      ),
                                      builder: (context) => JourneyInfoDialog(
                                        title: week.title,
                                        description: week.description,
                                        purpose: week.purpose,
                                        weekNumber: week.weekNumber,
                                      ),
                                    );
                                  },
                                  child: const Icon(
                                    Icons.info_outline,
                                    color: Color(0xFFCBD5E1),
                                    size: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            week.description,
                            style: GoogleFonts.manrope(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isCompleted)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Color(0xFFEAB308),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 14,
                        ),
                      )
                    else if (enableNavigation)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Icon(
                          Icons.chevron_right_rounded,
                          color: Color(0xFFEAB308),
                          size: 24,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                // Step bars
                Row(
                  children: [
                    _buildStepBar(
                        const Color(0xFFEAB308),
                        isCompleted || (isActive && completedSteps >= 1),
                        context),
                    const SizedBox(width: 4),
                    _buildStepBar(
                        const Color(0xFFF97316),
                        isCompleted || (isActive && completedSteps >= 2),
                        context),
                    const SizedBox(width: 4),
                    _buildStepBar(
                        const Color(0xFFF43F5E),
                        isCompleted || (isActive && completedSteps >= 3),
                        context),
                    const SizedBox(width: 4),
                    _buildStepBar(
                        const Color(0xFF22C55E),
                        isCompleted || (isActive && completedSteps >= 4),
                        context),
                    const SizedBox(width: 4),
                    _buildStepBar(
                        const Color(0xFF3B82F6),
                        isCompleted || (isActive && completedSteps >= 5),
                        context),
                  ],
                ),
                if (isActive) ...[
                  const SizedBox(height: 8),
                  Text(
                    localization.stepsCompleted.contains('2')
                        ? localization.stepsCompleted
                            .replaceAll('2', '$completedSteps')
                        : '$completedSteps OF 5 STEPS COMPLETED',
                    style: GoogleFonts.manrope(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurfaceVariant,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    if (isLocked || !enableNavigation) {
      return cardContent;
    }

    return GestureDetector(
      onTap: () {
        final session = ref.read(activeLessonSessionProvider);
        final profile = ref.read(userProfileStreamProvider).value;
        final journeyType = session.isTeaching
            ? 'mentor_teach'
            : (profile?.journeyType ?? 'with_mentor');
        final familyId = session.isTeaching
            ? ref.read(teachingContextFamilyIdProvider)
            : null;

        debugPrint('Season Page Navigation: selectedWeek=${week.weekNumber}');

        NavigationHelper.goToJourneyProgress(
          context,
          journeyType,
          familyId: familyId,
          week: week.weekNumber,
        );
      },
      child: cardContent,
    );
  }

  Widget _buildStepBar(Color activeColor, bool isActive, BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        height: 4,
        decoration: BoxDecoration(
          color: isActive
              ? activeColor
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class FlockCard extends StatelessWidget {
  final FlockModel flock;

  const FlockCard({super.key, required this.flock});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    flock.nameKey == 'explorerGroup'
                        ? localization.explorerGroup
                        : flock.nameKey == 'adultDiscipleship'
                            ? localization.adultDiscipleship
                            : flock.nameKey,
                    style: GoogleFonts.manrope(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                Text(
                  '${flock.memberCount} ${localization.membersLabel}',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.onSurface,
              side: BorderSide(color: theme.colorScheme.outlineVariant),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              localization.manageLabel,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FamilySummaryCard extends StatelessWidget {
  final List<FamilyModel> families;

  const FamilySummaryCard({super.key, required this.families});

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.family_restroom,
                  color: theme.colorScheme.onPrimary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localization.familiesWalking,
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      families.isNotEmpty &&
                              families.first.descKey == 'mentorshipDesc'
                          ? localization.mentorshipDesc
                          : families.first.descKey,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.surface,
                foregroundColor: theme.colorScheme.onSurface,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                localization.viewFamilies,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DiscipleListItem extends StatelessWidget {
  final DiscipleModel disciple;

  const DiscipleListItem({super.key, required this.disciple});

  Color _getStatusColor(String status) {
    switch (status) {
      case 'steady':
        return const Color(0xFF10B981);
      case 'high_growth':
        return const Color(0xFF8B5CF6);
      case 'new':
        return const Color(0xFF3B82F6);
      default:
        return const Color(0xFF64748B);
    }
  }

  String _getLocalizedStatus(BuildContext context, String status) {
    final loc = AppLocalizations.of(context)!;
    switch (status) {
      case 'steady':
        return loc.statusSteady;
      case 'high_growth':
        return loc.growthHigh;
      case 'new':
        return loc.growthNew;
      default:
        return loc.statusActive;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(disciple.growth);
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.2),
            child: Text(
              disciple.nameKey.isNotEmpty
                  ? (disciple.nameKey == 'disciple_austin'
                      ? 'A'
                      : disciple.nameKey == 'disciple_milli'
                          ? 'M'
                          : disciple.nameKey == 'disciple_james'
                              ? 'J'
                              : disciple.nameKey[0])
                  : '?',
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  disciple.nameKey == 'disciple_austin'
                      ? 'Austin Rivers'
                      : disciple.nameKey == 'disciple_milli'
                          ? 'Milli Grace'
                          : disciple.nameKey == 'disciple_james'
                              ? 'James Wilson'
                              : disciple.nameKey,
                  style: GoogleFonts.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8.0,
                  children: [
                    Text(
                      loc.statusJoinedToday,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outlineVariant,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Text(
                      _getLocalizedStatus(context, disciple.growth),
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class JourneyInfoDialog extends StatelessWidget {
  final String title;
  final String description;
  final String purpose;
  final int weekNumber;

  const JourneyInfoDialog({
    super.key,
    required this.title,
    required this.description,
    required this.purpose,
    required this.weekNumber,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${localization.weekStr} $weekNumber',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFFEAB308),
                  letterSpacing: 1.0,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.manrope(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            description,
            style: GoogleFonts.manrope(
              fontSize: 16,
              height: 1.5,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Purpose',
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            purpose,
            style: GoogleFonts.manrope(
              fontSize: 16,
              height: 1.5,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
