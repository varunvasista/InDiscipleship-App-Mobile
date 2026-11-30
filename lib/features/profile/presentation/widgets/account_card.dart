import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../providers/profile_providers.dart';
import 'deactivate_account_tile.dart';

class AccountCard extends ConsumerWidget {
  const AccountCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

    final profileAsync = ref.watch(userProfileStreamProvider);
    final profile = profileAsync.value;
    final isDiscipleWithMentor = profile?.role != 'mentor' &&
        profile?.journeyType == 'with_mentor' &&
        profile?.mentorConnected == true;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: isDark
            ? theme.colorScheme.surfaceContainerHighest
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 24, top: 24, bottom: 8),
            child: Text(
              localization.profileAccount,
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          _buildRow(
            context,
            title: localization.editProfile,
            icon: Icons.person_outline,
            onTap: () => context.push('/edit-profile'),
          ),
          const Divider(height: 1, indent: 24, endIndent: 24),
          _buildRow(
            context,
            title: localization.notificationsTitle,
            icon: Icons.notifications_none_outlined,
            onTap: () => context.push('/notification-permission', extra: true),
          ),
          const Divider(height: 1, indent: 24, endIndent: 24),
          _buildRow(
            context,
            title: localization.changeReminders,
            icon: Icons.access_time,
            onTap: () => context.push('/reminder-settings'),
          ),
          if (isDiscipleWithMentor) ...[
            const Divider(height: 1, indent: 24, endIndent: 24),
            _buildRow(
              context,
              title: localization.changeMentor,
              icon: Icons.swap_horiz,
              onTap: () => context.push('/find-mentor?changing=true'),
            ),
          ],
          const Divider(height: 1, indent: 24, endIndent: 24),
          const DeactivateAccountTile(),
          // const Divider(height: 1, indent: 24, endIndent: 24),
          // _buildRow(
          //   context,
          //   title: localization.changeRole,
          //   icon: Icons.sync_alt, // or switch_account
          //   onTap: () => context.push('/change-role'),
          // ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildRow(
    BuildContext context, {
    required String title,
    IconData? icon,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                ],
                Text(
                  title,
                  style: GoogleFonts.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            Icon(
              Icons.chevron_right,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
