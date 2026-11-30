import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

class KeyBibleVerseCard extends StatelessWidget {
  final String title;
  final String verseContent;

  const KeyBibleVerseCard({
    super.key,
    required this.title,
    required this.verseContent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryGold.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryGold.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const Icon(
                Icons.bookmark_outline,
                color: AppColors.primaryGold,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            verseContent,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontStyle: FontStyle.italic,
              height: 1.6,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
