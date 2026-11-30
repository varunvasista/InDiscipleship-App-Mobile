import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/core/navigation/navigation_helper.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/mentor/providers/teaching_providers.dart';

class AppBottomNavigation extends ConsumerWidget {
  final int currentIndex;

  const AppBottomNavigation({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    final profile = ref.watch(userProfileStreamProvider).value;
    final isMentor = profile?.role == 'mentor';

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildNavItem(
                context,
                icon: Icons.home_rounded,
                label: l10n.navHome,
                index: 0,
                onTap: () {
                  final targetRoute = ref.read(currentHomeRouteProvider);
                  context.go(targetRoute);
                },
              ),
              _buildNavItem(
                context,
                icon: isMentor
                    ? Icons.mail_outline_rounded
                    : Icons.explore_rounded,
                label: isMentor ? l10n.invitesTitle : l10n.navSeason,
                index: 1,
                onTap: () {
                  if (isMentor) {
                    context.go('/mentor-invites');
                  } else {
                    final profile = ref.read(userProfileStreamProvider).value;
                    final journeyType = profile?.journeyType ?? 'with_mentor';
                    NavigationHelper.goToSeason(context, journeyType);
                  }
                },
              ),
              _buildCenterItem(
                context,
                icon: isMentor
                    ? Icons.school_outlined
                    : Icons.calendar_today_rounded,
                label: isMentor ? l10n.navTeach : l10n.navToday,
                index: 2,
                onTap: () {
                  if (isMentor) {
                    context.go('/mentor-teach');
                  } else {
                    final profile = ref.read(userProfileStreamProvider).value;
                    final session = ref.read(activeLessonSessionProvider);
                    final journeyType = session.isTeaching
                        ? 'mentor_teach'
                        : (profile?.journeyType ?? 'with_mentor');
                    if (session.isTeaching) {
                      NavigationHelper.goToToday(
                        context,
                        journeyType,
                        familyId: ref.read(teachingContextFamilyIdProvider),
                      );
                    } else {
                      NavigationHelper.goToJourneyProgress(
                          context, journeyType);
                    }
                  }
                },
              ),
              _buildNavItem(
                context,
                icon: Icons.chat_bubble_outline_rounded,
                label: l10n.community,
                index: 3,
                onTap: () {
                  context.go('/community');
                },
              ),
              _buildNavItem(
                context,
                icon: Icons.person_rounded,
                label: l10n.navProfile,
                index: 4,
                onTap: () {
                  final profile = ref.read(userProfileStreamProvider).value;
                  final isMentor = profile?.role == 'mentor';
                  if (isMentor) {
                    context.go('/mentor-profile');
                  } else {
                    context.go('/profile');
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int index,
    required VoidCallback onTap,
  }) {
    final isSelected = currentIndex == index;
    final theme = Theme.of(context);
    final color = isSelected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int index,
    required VoidCallback onTap,
  }) {
    final isSelected = currentIndex == index;
    final theme = Theme.of(context);
    final color = isSelected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5);

    return InkWell(
      onTap: onTap,
      child: Transform.translate(
        offset: const Offset(0, -8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color:
                        (isSelected ? theme.colorScheme.primary : Colors.black)
                            .withValues(alpha: 0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: isSelected ? theme.colorScheme.onPrimary : color,
                size: 28,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
