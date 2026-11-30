import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/features/profile/presentation/widgets/deactivate_account_tile.dart';

class MentorSettingsCard extends StatelessWidget {
  const MentorSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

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
              localization.settingsTitle,
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          _buildRow(
            context,
            icon: Icons.person_outline,
            title: localization.editProfile,
            onTap: () {
              context.push('/edit-profile');
            },
          ),
          const Divider(height: 1, indent: 24, endIndent: 24),
          _buildRow(
            context,
            icon: Icons.workspace_premium_outlined,
            title: localization.updateMentorProfile,
            onTap: () {
              context.push('/update-mentor-profile');
            },
          ),
          const Divider(height: 1, indent: 24, endIndent: 24),
          _buildRow(
            context,
            icon: Icons.help_outline,
            title: localization.helpAndSupport,
            onTap: () {
              context.push('/help-support');
            },
          ),
          const Divider(height: 1, indent: 24, endIndent: 24),
          _buildRow(
            context,
            icon: Icons.quiz_outlined,
            title: 'FAQ',
            onTap: () {
              context.push('/faq');
            },
          ),
          const Divider(height: 1, indent: 24, endIndent: 24),
          _buildRow(
            context,
            icon: Icons.feedback,
            title: localization.feedback,
            onTap: () {
              context.push('/feedback');
            },
          ),
          const Divider(height: 1, indent: 24, endIndent: 24),
          _buildRow(
            context,
            icon: Icons.info_outline,
            title: localization.appInformation,
            onTap: () {
              context.push('/app-information');
            },
          ),
          const Divider(height: 1, indent: 24, endIndent: 24),
          const DeactivateAccountTile(),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildRow(
    BuildContext context, {
    required IconData icon,
    required String title,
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
                Icon(icon, size: 26, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 16),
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
