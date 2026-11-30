import 'package:flutter/material.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';

enum TrackerStepState { completed, active, upcoming }

class LessonProgressTracker extends StatelessWidget {
  final int currentStep;

  const LessonProgressTracker({super.key, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final steps = [
      l10n.dailyCompletionStagePreCheckIn,
      l10n.dailyCompletionStageCheckIn,
      l10n.dailyCompletionStageConnect,
      l10n.dailyCompletionStageDiscover,
      l10n.dailyCompletionStageChallenge,
      l10n.dailyCompletionStageStillThirsty,
    ];
    const stageColors = [
      AppColors.preCheckInColor,
      AppColors.checkInColor,
      AppColors.connectColor,
      AppColors.discoverColor,
      AppColors.challengeColor,
      AppColors.stillThirstyColor,
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Horizontal line
            Positioned(
              top: 15, // Vertically centered with the circles
              left: constraints.maxWidth / (steps.length * 2),
              right: constraints.maxWidth / (steps.length * 2),
              child: Row(
                children: List.generate(steps.length - 1, (index) {
                  final isReached = index <= currentStep;
                  return Expanded(
                    child: Container(
                      height: 2,
                      color: isReached
                          ? stageColors[index]
                          : const Color(0xFFF0E6D2),
                    ),
                  );
                }),
              ),
            ),
            // Steps
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(steps.length, (index) {
                TrackerStepState state;
                if (index < currentStep) {
                  state = TrackerStepState.completed;
                } else if (index == currentStep) {
                  state = TrackerStepState.active;
                } else {
                  state = TrackerStepState.upcoming;
                }

                return _buildStepItem(
                  context,
                  steps[index],
                  state,
                  stageColors[index],
                );
              }),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStepItem(
    BuildContext context,
    String label,
    TrackerStepState state,
    Color stageColor,
  ) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final Color circleColor;
    final double circleSize;
    final Color textColor;

    switch (state) {
      case TrackerStepState.completed:
        circleColor = stageColor;
        circleSize = 16.0;
        textColor = isDarkMode ? AppColors.lightText : AppColors.darkText;
        break;
      case TrackerStepState.active:
        circleColor = stageColor;
        circleSize = 32.0;
        textColor = isDarkMode ? AppColors.lightText : AppColors.darkText;
        break;
      case TrackerStepState.upcoming:
        circleColor =
            isDarkMode ? const Color(0xFF2C2C2A) : const Color(0xFFF0E6D2);
        circleSize = 16.0;
        textColor = stageColor;
        break;
    }

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 32, // Fixed height to align all circles by their centers
            child: Center(
              child: Container(
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  color: circleColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: textColor,
              fontWeight: state == TrackerStepState.active
                  ? FontWeight.bold
                  : FontWeight.w500,
              fontSize: 11,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
