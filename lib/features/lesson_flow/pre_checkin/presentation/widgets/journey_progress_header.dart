import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../lesson_flow/shared/presentation/widgets/lesson_progress_tracker.dart';

class JourneyProgressHeader extends StatelessWidget {
  final String headerText;
  final int currentStep;

  const JourneyProgressHeader({
    super.key,
    required this.headerText,
    this.currentStep = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          headerText,
          style: theme.textTheme.labelLarge?.copyWith(
            color: AppColors.secondaryText,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 16),
        LessonProgressTracker(currentStep: currentStep),
      ],
    );
  }
}
