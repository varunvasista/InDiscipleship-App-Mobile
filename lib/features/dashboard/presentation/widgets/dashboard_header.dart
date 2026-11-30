import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/notifications/presentation/providers/notification_providers.dart';

import 'package:indiscipleship/features/mentor/presentation/widgets/mentor_dashboard_header.dart';

class DashboardHeader extends ConsumerWidget implements PreferredSizeWidget {
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profileAsync = ref.watch(profileProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    final isMentor = profileAsync.value?.role == 'mentor';
    if (isMentor) {
      return const MentorDashboardHeader();
    }

    return AppBar(
      backgroundColor: theme.colorScheme.surface,
      elevation: 0,
      centerTitle: true,
      title: Text(
        'In Discipleship',
        style: GoogleFonts.manrope(
          fontWeight: FontWeight.w900,
          fontSize: 20, // Slightly larger to match the new image proportion
          color: theme.colorScheme.onSurface,
          letterSpacing: 0.5,
        ),
      ),
      actions: [
        IconButton(
          icon: unreadCount > 0
              ? Badge(
                  label: Text(unreadCount.toString()),
                  backgroundColor: Colors.red,
                  child: Icon(
                    Icons.notifications_none_outlined,
                    color: theme.colorScheme.onSurface,
                  ),
                )
              : Icon(
                  Icons.notifications_none_outlined,
                  color: theme.colorScheme.onSurface,
                ),
          onPressed: () {
            context.push('/notifications');
          },
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
