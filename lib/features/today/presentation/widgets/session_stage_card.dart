import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/today_session_model.dart';
import '../../../../l10n/app_localizations.dart';

class SessionStageCard extends StatelessWidget {
  final SessionStageModel stage;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isEnabled;
  final String startLabel;
  final String nextUpLabel;

  const SessionStageCard({
    super.key,
    required this.stage,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isEnabled = true,
    required this.startLabel,
    required this.nextUpLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isFaded = stage.status == SessionStageStatus.upcoming;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: isEnabled ? onTap : null,
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Opacity(
                  opacity: isFaded ? 0.6 : 1.0,
                  child: Row(
                    children: [
                      // Left Accent Bar
                      Container(
                        width: 4,
                        height: 80, // Approximate height
                        color: stage.status == SessionStageStatus.completed
                            ? const Color(0xFF22C55E)
                            : stage.accentColor,
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              // Icon Container
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: stage.status ==
                                          SessionStageStatus.completed
                                      ? const Color(0xFF22C55E)
                                          .withValues(alpha: 0.1)
                                      : stage.accentColor
                                          .withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  stage.status == SessionStageStatus.completed
                                      ? Icons.check_circle
                                      : stage.icon,
                                  color: stage.status ==
                                          SessionStageStatus.completed
                                      ? const Color(0xFF22C55E)
                                      : stage.accentColor,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Text Content
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      title,
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      stage.status ==
                                              SessionStageStatus.completed
                                          ? AppLocalizations.of(context)!
                                              .todayCompleted
                                          : subtitle,
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: stage.status ==
                                                SessionStageStatus.completed
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                        color: stage.status ==
                                                SessionStageStatus.completed
                                            ? const Color(0xFF22C55E)
                                            : theme
                                                .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Optional trailing widget
                              if (stage.hasStartButton && isEnabled)
                                ElevatedButton(
                                  onPressed: isEnabled ? onTap : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryGold,
                                    foregroundColor: AppColors.darkText,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    startLabel,
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                )
                              else if (stage.status ==
                                      SessionStageStatus.completed &&
                                  isEnabled)
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: theme.colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.3),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (stage.hasBadge)
                Positioned(
                  top: -8,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: stage.accentColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      nextUpLabel,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
