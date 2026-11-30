import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/features/profile/presentation/providers/privacy_settings_provider.dart';

class VisibilitySelector extends ConsumerWidget {
  const VisibilitySelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final currentState = ref.watch(privacySettingsProvider);
    final currentVisibility = currentState.profileVisibility;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            localization.privacyProfileVisibility,
            style: GoogleFonts.manrope(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          _buildOption(
            context: context,
            ref: ref,
            title: localization.privacyPublic,
            value: 'public',
            currentVisibility: currentVisibility,
            theme: theme,
          ),
          _buildOption(
            context: context,
            ref: ref,
            title: localization.privacyCommunityOnly,
            value: 'community_only',
            currentVisibility: currentVisibility,
            theme: theme,
          ),
          _buildOption(
            context: context,
            ref: ref,
            title: localization.privacyPrivate,
            value: 'private',
            currentVisibility: currentVisibility,
            theme: theme,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildOption({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required String value,
    required String currentVisibility,
    required ThemeData theme,
  }) {
    final isSelected = value == currentVisibility;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 32.0,
        vertical: 4.0,
      ),
      title: Text(
        title,
        style: GoogleFonts.manrope(
          fontSize: 16,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color:
              isSelected ? AppColors.primaryGold : theme.colorScheme.onSurface,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check, color: AppColors.primaryGold)
          : null,
      onTap: () {
        ref.read(privacySettingsProvider.notifier).setProfileVisibility(value);
        context.pop();
      },
    );
  }
}
