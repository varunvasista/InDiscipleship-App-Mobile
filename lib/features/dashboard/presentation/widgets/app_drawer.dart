import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/features/profile/presentation/widgets/logout_button.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';

class AppDrawer extends ConsumerWidget {
  static const _notesRoutes = {
    '/season',
    '/today',
    '/journey-progress',
    '/wm-today',
    '/wm-journey-progress',
    '/mentor-teach',
  };

  final String currentRoute;

  const AppDrawer({super.key, required this.currentRoute});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    final profile = ref.watch(userProfileStreamProvider).value;
    final showNotes = _notesRoutes.contains(currentRoute) &&
        (profile?.role == 'mentor' || profile?.journeyType == 'with_mentor');

    return Drawer(
      backgroundColor: theme.colorScheme.surface,
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 32),
            // Header Logo/Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.explore_outlined,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'In Discipleship',
                    style: GoogleFonts.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _buildDrawerItem(
                    context,
                    icon: Icons.chat_bubble_outline_rounded,
                    title: localization.community,
                    route: '/community',
                  ),
                  if (showNotes)
                    _buildDrawerItem(
                      context,
                      icon: Icons.sticky_note_2_outlined,
                      title: localization.notesTitle,
                      route: '/notes?from=${Uri.encodeComponent(currentRoute)}',
                    ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.contact_support_outlined,
                    title: 'Contact Us',
                    route:
                        '/help-support?from=${Uri.encodeComponent(currentRoute)}',
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: LogoutButton(),
            ),
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) {
                final version = snapshot.data?.version;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Text(
                    version == null
                        ? 'Version unavailable'
                        : 'Version $version',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String route,
  }) {
    final theme = Theme.of(context);
    final isSelected = currentRoute == route;

    return ListTile(
      leading: Icon(
        icon,
        color: isSelected
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurfaceVariant,
      ),
      title: Text(
        title,
        style: GoogleFonts.manrope(
          fontSize: 15,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          color: theme.colorScheme.onSurface,
        ),
      ),
      selected: isSelected,
      selectedTileColor: theme.colorScheme.primary.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: () {
        Navigator.of(context).pop();
        context.go(route);
      },
    );
  }
}
