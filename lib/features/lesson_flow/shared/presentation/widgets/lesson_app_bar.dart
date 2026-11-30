import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';

import 'package:indiscipleship/providers/lesson_provider.dart';

class LessonAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const LessonAppBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final session = ref.watch(activeLessonSessionProvider);
    final progress = session.userProgress;
    final lessonAsync = ref.watch(currentLessonProvider);

    final isReview = ref.watch(activeLessonSessionProvider).sessionType ==
        LessonSessionType.review;
    final queryWeek = GoRouterState.of(context).uri.queryParameters['week'];
    final queryDay = GoRouterState.of(context).uri.queryParameters['day'];

    final week = queryWeek != null
        ? int.tryParse(queryWeek)
        : (lessonAsync.value?.week ?? progress?.currentWeek ?? 1);
    final day = queryDay != null
        ? int.tryParse(queryDay)
        : (lessonAsync.value?.day ?? progress?.currentDay ?? 1);

    return AppBar(
      elevation: 0,
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Week $week – Day $day',
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          if (isReview) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.2)),
              ),
              child: Text(
                'Review',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ],
      ),
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
        onPressed: () => context.pop(),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
