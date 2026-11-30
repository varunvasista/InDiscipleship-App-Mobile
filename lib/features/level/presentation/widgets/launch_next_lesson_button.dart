import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';

class LaunchNextLessonButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const LaunchNextLessonButton({
    super.key,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      height: 60,
      margin: const EdgeInsets.symmetric(vertical: 24),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: onTap == null
              ? theme.colorScheme.surfaceContainerHighest
              : AppColors.primaryGold,
          foregroundColor: theme.colorScheme.onPrimary,
          disabledForegroundColor: theme.colorScheme.onSurfaceVariant,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: onTap == null
                ? theme.colorScheme.onSurfaceVariant
                : theme.colorScheme.onPrimary,
          ),
        ),
      ),
    );
  }
}
