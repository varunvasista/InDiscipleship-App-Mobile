import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/active_week_model.dart';
import '../../../../l10n/app_localizations.dart';

class WeeklyToolsSection extends StatelessWidget {
  final List<WeeklyToolModel> tools;
  final VoidCallback onLaunchLesson;

  const WeeklyToolsSection({
    super.key,
    required this.tools,
    required this.onLaunchLesson,
  });

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'book':
        return Icons.menu_book_rounded;
      case 'celebration':
        return Icons.celebration_rounded;
      case 'target':
        return Icons.track_changes_rounded;
      default:
        return Icons.star_border_rounded;
    }
  }

  String _getLocalizedTitle(AppLocalizations l10n, String key) {
    switch (key) {
      case 'todayReflectionJournal':
        return l10n.todayReflectionJournal;
      case 'todayWeeklyCelebration':
        return l10n.todayWeeklyCelebration;
      case 'todayTapInReflection':
        return l10n.todayTapInReflection;
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.todayWeeklyTools,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 16),
          // Tools Row
          Row(
            children: tools.map((tool) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 8,
                    ),
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color ?? theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color:
                              theme.colorScheme.shadow.withValues(alpha: 0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getIconData(tool.icon),
                          color: const Color(0xFFEAB308), // Yellow icon
                          size: 24,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _getLocalizedTitle(
                            l10n,
                            tool.titleKey,
                          ).replaceAll(' ', '\n'), // Allows wrapping nicely
                          textAlign: TextAlign.center,
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          // Launch Next Lesson Button
          SizedBox(
            height: 60,
            child: ElevatedButton(
              onPressed: onLaunchLesson,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.todayLaunchNextLesson,
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32), // Bottom padding
        ],
      ),
    );
  }
}
