import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../providers/theme_mode_provider.dart';
import '../../../../core/localization/locale_provider.dart';
import 'appearance_selector.dart';
import 'package:country_flags/country_flags.dart';

class PreferencesCard extends ConsumerWidget {
  const PreferencesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    final currentMode = ref.watch(themeModeProvider);
    String currentModeText;
    switch (currentMode) {
      case ThemeMode.light:
        currentModeText = localization.appearanceLight;
        break;
      case ThemeMode.dark:
        currentModeText = localization.appearanceDark;
        break;
      case ThemeMode.system:
        currentModeText = localization.appearanceSystem;
        break;
    }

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
              localization.profilePreferences,
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.language_outlined,
                        size: 20,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          localization.language,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          softWrap: true,
                          style: GoogleFonts.manrope(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: ref.watch(localeProvider).languageCode,
                    icon: Icon(
                      Icons.expand_more,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    dropdownColor: theme.colorScheme.surface,
                    style: GoogleFonts.manrope(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    onChanged: (String? newCode) {
                      if (newCode != null) {
                        ref.read(localeProvider.notifier).setLocale(newCode);
                      }
                    },
                    items: [
                      _buildLanguageItem('en', localization.english, 'US'),
                      _buildLanguageItem('es', localization.spanish, 'ES'),
                      _buildLanguageItem('te', localization.telugu, 'IN'),
                      _buildLanguageItem('hi', localization.hindi, 'IN'),
                      _buildLanguageItem('fr', localization.french, 'FR'),
                      _buildLanguageItem('ar', localization.arabic, 'SA'),
                      _buildLanguageItem('de', localization.german, 'DE'),
                      _buildLanguageItem('it', localization.italian, 'IT'),
                      _buildLanguageItem('ja', localization.japanese, 'JP'),
                      _buildLanguageItem('ko', localization.korean, 'KR'),
                      _buildLanguageItem('pt', localization.portuguese, 'PT'),
                      _buildLanguageItem('zh', localization.chinese, 'CN'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, indent: 24, endIndent: 24),
          _buildRow(
            context,
            title: localization.appearanceTitle,
            value: currentModeText,
            icon: Icons.palette_outlined,
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const AppearanceSelector(),
              );
            },
          ),
          const Divider(height: 1, indent: 24, endIndent: 24),
          _buildRow(
            context,
            title: 'FAQ',
            value: null,
            icon: Icons.quiz_outlined,
            onTap: () => context.push('/faq'),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  DropdownMenuItem<String> _buildLanguageItem(
    String languageCode,
    String languageName,
    String countryCode,
  ) {
    return DropdownMenuItem<String>(
      value: languageCode,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CountryFlag.fromCountryCode(
              countryCode,
              height: 24,
              width: 24,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            languageName,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    BuildContext context, {
    required String title,
    required String? value,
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
            Expanded(
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: 20,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: true,
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (value != null) ...[
                    Flexible(
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: true,
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
