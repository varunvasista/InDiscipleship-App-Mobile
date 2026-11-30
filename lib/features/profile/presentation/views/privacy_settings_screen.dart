import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/features/legal/presentation/widgets/privacy_policy_dialog.dart';
import 'package:indiscipleship/features/profile/presentation/providers/privacy_settings_provider.dart';
import 'package:indiscipleship/features/profile/presentation/widgets/visibility_selector.dart';

class PrivacySettingsScreen extends ConsumerWidget {
  const PrivacySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final privacyState = ref.watch(privacySettingsProvider);

    String visibilityText;
    switch (privacyState.profileVisibility) {
      case 'public':
        visibilityText = localization.privacyPublic;
        break;
      case 'private':
        visibilityText = localization.privacyPrivate;
        break;
      case 'community_only':
      default:
        visibilityText = localization.privacyCommunityOnly;
        break;
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text(
          localization.profilePrivacySettings,
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionCard(
                context: context,
                title: localization.privacyAccountSection,
                isDark: isDark,
                children: [
                  _buildRow(
                    context: context,
                    title: localization.privacyProfileVisibility,
                    value: visibilityText,
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (context) => const VisibilitySelector(),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSectionCard(
                context: context,
                title: localization.privacyCommunicationSection,
                isDark: isDark,
                children: [
                  _buildSwitchRow(
                    context: context,
                    title: localization.privacyReceiveMentorMsgs,
                    value: privacyState.receiveMentorMessages,
                    onChanged: (val) => ref
                        .read(privacySettingsProvider.notifier)
                        .setReceiveMentorMessages(val),
                  ),
                  const Divider(height: 1, indent: 24, endIndent: 24),
                  _buildSwitchRow(
                    context: context,
                    title: localization.privacyReceiveCommunityUpdates,
                    value: privacyState.receiveCommunityUpdates,
                    onChanged: (val) => ref
                        .read(privacySettingsProvider.notifier)
                        .setReceiveCommunityUpdates(val),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSectionCard(
                context: context,
                title: localization.privacyDataSecuritySection,
                isDark: isDark,
                children: [
                  _buildRow(
                    context: context,
                    title: localization.privacyDeleteAccount,
                    textColor: Colors.red,
                    hideChevron: true,
                    onTap: () => _showDeleteConfirmation(context, localization),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSectionCard(
                context: context,
                title: localization.privacyLegalSection,
                isDark: isDark,
                children: [
                  _buildRow(
                    context: context,
                    title: localization.privacyPolicy,
                    onTap: () => showPrivacyPolicyDialog(context),
                  ),
                  const Divider(height: 1, indent: 24, endIndent: 24),
                  _buildRow(
                    context: context,
                    title: localization.privacyTerms,
                    onTap: () => showTermsConditionsDialog(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required BuildContext context,
    required String title,
    required bool isDark,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24.0),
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
              title,
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          ...children,
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildRow({
    required BuildContext context,
    required String title,
    String? value,
    Color? textColor,
    bool hideChevron = false,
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
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: textColor ?? theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 16),
            if (value != null)
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            if (value != null && !hideChevron) const SizedBox(width: 8),
            if (!hideChevron)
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

  Widget _buildSwitchRow({
    required BuildContext context,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primaryGold,
            inactiveTrackColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    AppLocalizations localization,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            localization.privacyDeleteAccountTitle,
            style: GoogleFonts.manrope(fontWeight: FontWeight.w800),
          ),
          content: Text(
            localization.privacyDeleteAccountWarning,
            style: GoogleFonts.manrope(),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          actions: [
            TextButton(
              onPressed: () => context.pop(),
              child: Text(
                localization.profileLogoutCancel,
                style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
              ),
            ),
            ElevatedButton(
              onPressed: () => context.pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                localization.privacyDelete,
                style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }
}
