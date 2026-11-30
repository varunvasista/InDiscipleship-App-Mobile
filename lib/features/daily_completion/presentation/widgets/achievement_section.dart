import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

class AchievementSection extends StatelessWidget {
  const AchievementSection({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primaryGold.withValues(alpha: 0.15),
            border: Border.all(
              color: AppColors.primaryGold.withValues(alpha: 0.5),
              width: 2,
            ),
          ),
          child: const Center(
            child: Icon(
              Icons.workspace_premium, // Or Icons.military_tech
              size: 64,
              color: AppColors.primaryGold,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          localization.dailyCompletionAchievementLabel.toUpperCase(),
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: AppColors.primaryGold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          localization.dailyCompletionAchievementTitle,
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
