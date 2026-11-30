import 'package:flutter/material.dart';

/// Reusable Page Indicator for Onboarding Screens (● ○ ○).
class OnboardingPageIndicator extends StatelessWidget {
  final int activeIndex;

  const OnboardingPageIndicator({super.key, required this.activeIndex});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        final isActive = index == activeIndex;
        if (isActive) {
          return Container(
            width: 24,
            height: 6,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(3),
            ),
          );
        } else {
          return Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
          );
        }
      }),
    );
  }
}
