import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/notifications/presentation/providers/notification_providers.dart';

class MentorDashboardHeader extends ConsumerWidget
    implements PreferredSizeWidget {
  final bool showDrawer;

  const MentorDashboardHeader({super.key, this.showDrawer = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return SafeArea(
      child: Container(
        height: kToolbarHeight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (showDrawer)
              Builder(
                builder: (drawerContext) => IconButton(
                  onPressed: () => Scaffold.of(drawerContext).openDrawer(),
                  icon: Icon(
                    Icons.menu,
                    color: theme.colorScheme.onSurface,
                  ),
                  tooltip:
                      MaterialLocalizations.of(context).openAppDrawerTooltip,
                ),
              )
            else
              const SizedBox(width: 44),
            Text(
              'In Discipleship',
              style: GoogleFonts.manrope(
                fontWeight: FontWeight.w900,
                fontSize: 20,
                color: theme.colorScheme.onSurface,
                letterSpacing: 0.5,
              ),
            ),
            GestureDetector(
              onTap: () {
                context.push('/notifications');
              },
              child: unreadCount > 0
                  ? Badge(
                      label: Text(unreadCount.toString()),
                      backgroundColor: Colors.red,
                      offset: const Offset(-4, 4),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.notifications_none_outlined,
                          color: theme.colorScheme.onSurface,
                          size: 24,
                        ),
                      ),
                    )
                  : Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.notifications_none_outlined,
                        color: theme.colorScheme.onSurface,
                        size: 24,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
