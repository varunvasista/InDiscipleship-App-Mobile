import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/dashboard_providers.dart';

class ProgressCard extends ConsumerWidget {
  const ProgressCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    final userAsync = ref.watch(userProvider);

    final double progress =
        (userAsync.value?.progressPercentage ?? 0.75).clamp(0.0, 1.0);
    final user = userAsync.value;
    final int streak =
        user == null || user.completedLessons == 0 ? 0 : user.dayStreak;
    final int badges = userAsync.value?.badges ?? 6;
    final stageColors = user?.journeyType == 'without_mentor'
        ? const [
            AppColors.checkInColor,
            AppColors.connectColor,
            AppColors.discoverColor,
            AppColors.challengeColor,
            AppColors.stillThirstyColor,
          ]
        : const [
            AppColors.preCheckInColor,
            AppColors.checkInColor,
            AppColors.connectColor,
            AppColors.discoverColor,
            AppColors.challengeColor,
            AppColors.stillThirstyColor,
          ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  localization.yourProgress,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                  style: GoogleFonts.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              Icon(
                Icons.trending_up_rounded,
                color: const Color(0xFFE8C245),
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Circular Progress
          SizedBox(
            width: 120,
            height: 120,
            child: CustomPaint(
              painter: _StageProgressPainter(
                progress: progress,
                stageColors: stageColors,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: GoogleFonts.manrope(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      localization.completed.toUpperCase(),
                      style: GoogleFonts.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurfaceVariant,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),

          // Bottom Stats Row
          Row(
            children: [
              Expanded(
                child: _StatBox(
                  value: streak.toString(),
                  label: localization.dayStreak.toUpperCase(),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _StatBox(
                  value: badges.toString(),
                  label: localization.badges.toUpperCase(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StageProgressPainter extends CustomPainter {
  final double progress;
  final List<Color> stageColors;

  const _StageProgressPainter({
    required this.progress,
    required this.stageColors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 10.0;
    const segmentGap = 0.04;
    final segmentSweep = 2 * math.pi / stageColors.length;
    final trackSweep = segmentSweep - segmentGap;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.shortestSide - strokeWidth) / 2,
    );

    for (var index = 0; index < stageColors.length; index++) {
      final startAngle = -math.pi / 2 + segmentSweep * index + segmentGap / 2;
      canvas.drawArc(
        rect,
        startAngle,
        trackSweep,
        false,
        Paint()
          ..color = stageColors[index].withValues(alpha: 0.2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
      if (progress > 0) {
        canvas.drawArc(
          rect,
          startAngle,
          trackSweep * progress,
          false,
          Paint()
            ..color = stageColors[index]
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StageProgressPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.stageColors != stageColors;
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;

  const _StatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: GoogleFonts.manrope(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
