import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

class ProgressTracker extends StatelessWidget {
  final int activeStageIndex;

  const ProgressTracker({super.key, required this.activeStageIndex});

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final stages = [
      localization.stageCheckIn,
      localization.stageConnect,
      localization.stageDiscover,
      localization.stageChallenge,
      localization.stageStillThirsty,
    ];
    const stageColors = [
      AppColors.checkInColor,
      AppColors.connectColor,
      AppColors.discoverColor,
      AppColors.challengeColor,
      AppColors.stillThirstyColor,
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(stages.length * 2 - 1, (index) {
          if (index % 2 != 0) {
            // Line
            final stageIndex = index ~/ 2;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: 15.0,
                ), // Center with 32px circle
                child: Container(
                  height: 2,
                  color: stageIndex <= activeStageIndex
                      ? stageColors[stageIndex]
                      : Colors.grey.withValues(alpha: 0.3),
                ),
              ),
            );
          }
          // Circle and Text
          final stageIndex = index ~/ 2;
          final isActive = stageIndex == activeStageIndex;
          final isPast = stageIndex < activeStageIndex;
          final stageColor = stageColors[stageIndex];

          return Expanded(
            flex: 2,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive
                        ? stageColor.withValues(alpha: 0.2)
                        : Colors.transparent,
                    border: Border.all(
                      color: isActive || isPast
                          ? stageColor
                          : Colors.grey.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                  child: isActive
                      ? Center(
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: stageColor,
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 8),
                Text(
                  stages[stageIndex],
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                    color: isActive || isPast ? stageColor : Colors.grey,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
