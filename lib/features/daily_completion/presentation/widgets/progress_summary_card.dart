import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

Future<void> showProgressSummaryPreview(
  BuildContext context, {
  required bool showPreCheckIn,
}) async {
  final dialog = showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: SingleChildScrollView(
        child: ProgressSummaryCard(showPreCheckIn: showPreCheckIn),
      ),
    ),
  );

  await Future<void>.delayed(const Duration(seconds: 2));
  if (context.mounted) {
    Navigator.of(context, rootNavigator: true).pop();
  }
  await dialog;
}

class ProgressSummaryCard extends StatelessWidget {
  final bool showPreCheckIn;

  const ProgressSummaryCard({super.key, this.showPreCheckIn = false});

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final stageColors = [
      if (showPreCheckIn) AppColors.preCheckInColor,
      AppColors.checkInColor,
      AppColors.connectColor,
      AppColors.discoverColor,
      AppColors.challengeColor,
      AppColors.stillThirstyColor,
    ];
    final stages = [
      if (showPreCheckIn) localization.dailyCompletionStagePreCheckIn,
      localization.dailyCompletionStageCheckIn,
      localization.dailyCompletionStageConnect,
      localization.dailyCompletionStageDiscover,
      localization.dailyCompletionStageChallenge,
      localization.dailyCompletionStageStillThirsty,
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                localization.dailyCompletionProgressLabel.toUpperCase(),
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Row(
                children: [
                  Text(
                    localization.dailyCompletionProgressComplete,
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryGold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.stars,
                    color: AppColors.primaryGold,
                    size: 18,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                for (int i = 0; i < stageColors.length; i++) ...[
                  Expanded(
                    child: Container(
                      height: 8,
                      color: stageColors[i],
                    ),
                  ),
                  if (i != stageColors.length - 1) const SizedBox(width: 3),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (stages.length == 6) ...[
            Row(
              children: [
                Expanded(
                    child: _buildStageItem(
                        stages[0], theme, AppColors.preCheckInColor)),
                const SizedBox(width: 16),
                Expanded(
                    child: _buildStageItem(
                        stages[1], theme, AppColors.checkInColor)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _buildStageItem(
                        stages[2], theme, AppColors.connectColor)),
                const SizedBox(width: 16),
                Expanded(
                    child: _buildStageItem(
                        stages[3], theme, AppColors.discoverColor)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _buildStageItem(
                        stages[4], theme, AppColors.challengeColor)),
                const SizedBox(width: 16),
                Expanded(
                    child: _buildStageItem(
                        stages[5], theme, AppColors.stillThirstyColor)),
              ],
            ),
          ] else ...[
            Center(
                child:
                    _buildStageItem(stages[0], theme, AppColors.checkInColor)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _buildStageItem(
                        stages[1], theme, AppColors.connectColor)),
                const SizedBox(width: 16),
                Expanded(
                    child: _buildStageItem(
                        stages[2], theme, AppColors.discoverColor)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _buildStageItem(
                        stages[3], theme, AppColors.challengeColor)),
                const SizedBox(width: 16),
                Expanded(
                    child: _buildStageItem(
                        stages[4], theme, AppColors.stillThirstyColor)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStageItem(String stage, ThemeData theme, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
          child: const Icon(Icons.check, size: 14, color: Colors.white),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            stage,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
