import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/features/dashboard/data/models/season_models.dart';
import 'package:indiscipleship/features/level/data/models/level_models.dart';
import 'package:indiscipleship/features/dashboard/presentation/widgets/season_widgets.dart'
    show JourneyInfoDialog;

class MentorJourneyStatusCard extends StatelessWidget {
  final double progress;
  final int completedWeeks;
  final int totalWeeks;

  const MentorJourneyStatusCard({
    super.key,
    required this.progress,
    required this.completedWeeks,
    required this.totalWeeks,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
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
                          Color(0xFFEAB308)),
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
                      localization.weekCompletedMsg.contains('3')
                          ? localization.weekCompletedMsg
                              .replaceFirst('3', '$completedWeeks')
                          : 'Week $completedWeeks completed',
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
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

class MentorJourneyWeekItem extends StatelessWidget {
  final WeekJourneyModel week;
  final VoidCallback onTap;

  const MentorJourneyWeekItem(
      {super.key, required this.week, required this.onTap});

  @override
  Widget build(BuildContext context) {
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
                    GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          shape: const RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.vertical(top: Radius.circular(24)),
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
                              GestureDetector(
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(24)),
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
                    else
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

    return GestureDetector(
      onTap: onTap,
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

class MentorWeeklyProgressCard extends StatelessWidget {
  final String title;
  final String progressText;
  final String description;
  final double progressPercent;

  const MentorWeeklyProgressCard({
    super.key,
    required this.title,
    required this.progressText,
    required this.description,
    required this.progressPercent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                progressText,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryGold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progressPercent,
              minHeight: 8,
              backgroundColor: theme.colorScheme.outlineVariant,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primaryGold),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            softWrap: true,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class MentorDailyLessonCard extends StatelessWidget {
  final LessonDayModel lesson;
  final String dayText;
  final String titleText;
  final VoidCallback? onTap;

  const MentorDailyLessonCard({
    super.key,
    required this.lesson,
    required this.dayText,
    required this.titleText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color borderColor = Colors.transparent;
    Color iconColor = theme.colorScheme.onSurfaceVariant;
    IconData icon = Icons.lock_rounded;
    Color backgroundColor = theme.colorScheme.surfaceContainerHighest;
    double opacity = 1.0;

    // Mentor badges
    String badgeText = '';
    Color badgeColor = theme.colorScheme.onSurfaceVariant;
    Color badgeBgColor = Colors.transparent;

    switch (lesson.status) {
      case LessonStatus.completed:
        icon = Icons.check_circle_rounded;
        iconColor = Colors.green[500]!;
        badgeText = 'Completed ✓';
        badgeColor = Colors.green[700]!;
        badgeBgColor = Colors.green.withValues(alpha: 0.1);
        break;
      case LessonStatus.active:
        icon = Icons.play_circle_fill_rounded;
        iconColor = AppColors.primaryGold;
        borderColor = AppColors.primaryGold;
        badgeText = 'Current';
        badgeColor = AppColors.primaryGold;
        badgeBgColor = AppColors.primaryGold.withValues(alpha: 0.1);
        break;
      case LessonStatus.locked:
        icon = Icons.lock_rounded;
        opacity = 0.6;
        badgeText = 'Locked';
        badgeColor = theme.colorScheme.onSurfaceVariant;
        badgeBgColor = theme.colorScheme.surfaceContainerHighest;
        break;
    }

    return LayoutBuilder(builder: (context, constraints) {
      Widget content = Opacity(
        opacity: opacity,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 2),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color:
                        theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Center(
                  child: Text(
                    dayText.replaceAll(RegExp(r'[^0-9]'), ''),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      softWrap: true,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: badgeBgColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badgeText,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: badgeColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(icon, color: iconColor, size: 28),
            ],
          ),
        ),
      );

      if (onTap != null) {
        return GestureDetector(
          onTap: onTap,
          child: content,
        );
      }
      return content;
    });
  }
}
