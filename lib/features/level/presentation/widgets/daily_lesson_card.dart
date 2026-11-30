import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/level_models.dart';

class DailyLessonCard extends StatelessWidget {
  final LessonDayModel lesson;
  final String dayText;
  final String titleText;
  final String statusText;
  final VoidCallback? onTap;
  final bool isEnabled;

  const DailyLessonCard({
    super.key,
    required this.lesson,
    required this.dayText,
    required this.titleText,
    required this.statusText,
    this.onTap,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color borderColor = Colors.transparent;
    Color iconColor = theme.colorScheme.onSurfaceVariant;
    IconData icon = Icons.lock_rounded;
    Color backgroundColor = theme.colorScheme.surfaceContainerHighest;
    double opacity = 1.0;

    switch (lesson.status) {
      case LessonStatus.completed:
        icon = Icons.check_circle_rounded;
        iconColor = Colors.green[500]!;
        break;
      case LessonStatus.active:
        icon = Icons.play_circle_fill_rounded;
        iconColor = AppColors.primaryGold;
        borderColor = AppColors.primaryGold;
        break;
      case LessonStatus.locked:
        icon = Icons.lock_rounded;
        opacity = 0.6;
        break;
    }

    return LayoutBuilder(builder: (context, constraints) {
      return Opacity(
        opacity: opacity,
        child: InkWell(
          onTap: isEnabled && lesson.status != LessonStatus.locked
              ? onTap
              : null,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor, width: 2),
              boxShadow: [
                if (lesson.status != LessonStatus.locked)
                  BoxShadow(
                    color: theme.colorScheme.shadow.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
              ],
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
                      color: theme.colorScheme.outlineVariant.withValues(
                        alpha: 0.5,
                      ),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      dayText.replaceAll(
                          RegExp(r'[^0-9]'), ''), // Extract number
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
                      const SizedBox(height: 4),
                      Text(
                        statusText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        softWrap: true,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: lesson.status == LessonStatus.completed
                              ? Colors.green[600]
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: lesson.status == LessonStatus.active
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(icon, color: iconColor, size: 28),
              ],
            ),
          ),
        ),
      );
    });
  }
}
