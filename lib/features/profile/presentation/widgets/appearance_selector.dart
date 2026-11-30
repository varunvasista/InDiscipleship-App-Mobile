import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/providers/theme_mode_provider.dart';

class AppearanceSelector extends ConsumerWidget {
  const AppearanceSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final currentMode = ref.watch(themeModeProvider);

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
            localization.appearanceChoose,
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
            title: localization.appearanceLight,
            mode: ThemeMode.light,
            currentMode: currentMode,
            theme: theme,
          ),
          _buildOption(
            context: context,
            ref: ref,
            title: localization.appearanceDark,
            mode: ThemeMode.dark,
            currentMode: currentMode,
            theme: theme,
          ),
          _buildOption(
            context: context,
            ref: ref,
            title: localization.appearanceSystem,
            mode: ThemeMode.system,
            currentMode: currentMode,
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
    required ThemeMode mode,
    required ThemeMode currentMode,
    required ThemeData theme,
  }) {
    final isSelected = mode == currentMode;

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
        ref.read(themeModeProvider.notifier).setThemeMode(mode);
        context.pop();
      },
    );
  }
}
