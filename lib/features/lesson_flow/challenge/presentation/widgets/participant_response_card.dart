import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

enum ParticipantResponse { none, yes, maybe, no }

class ParticipantResponseCard extends StatelessWidget {
  final String name;
  final ParticipantResponse response;
  final ValueChanged<ParticipantResponse> onChanged;
  final bool showSymbols;

  const ParticipantResponseCard({
    super.key,
    required this.name,
    required this.response,
    required this.onChanged,
    this.showSymbols = false,
  });

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final String initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: isDark
                    ? theme.colorScheme.surfaceContainerHighest
                    : theme.colorScheme.surfaceContainerHighest.withValues(
                        alpha: 0.5,
                      ),
                child: Text(
                  initial,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                name,
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ResponseButton(
                  text: showSymbols
                      ? '✓ ${localization.yesOption}'
                      : localization.yesOption,
                  isSelected: response == ParticipantResponse.yes,
                  activeColor: Colors.green,
                  onTap: () => onChanged(ParticipantResponse.yes),
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ResponseButton(
                  text: showSymbols
                      ? '◯ ${localization.maybeOption}'
                      : localization.maybeOption,
                  isSelected: response == ParticipantResponse.maybe,
                  activeColor: AppColors.primaryGold,
                  onTap: () => onChanged(ParticipantResponse.maybe),
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ResponseButton(
                  text: showSymbols
                      ? '× ${localization.noOption}'
                      : localization.noOption,
                  isSelected: response == ParticipantResponse.no,
                  activeColor: Colors.red,
                  onTap: () => onChanged(ParticipantResponse.no),
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResponseButton extends StatelessWidget {
  final String text;
  final bool isSelected;
  final Color activeColor;
  final VoidCallback onTap;
  final bool isDark;

  const _ResponseButton({
    required this.text,
    required this.isSelected,
    required this.activeColor,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final Color bgColor = isSelected
        ? activeColor.withValues(alpha: isDark ? 0.2 : 0.1)
        : (theme.cardTheme.color ?? theme.colorScheme.surface);

    final Color borderColor = isSelected
        ? activeColor
        : theme.colorScheme.outlineVariant.withValues(alpha: 0.5);

    final Color textColor = isSelected
        ? activeColor
        : (isDark ? theme.colorScheme.onSurfaceVariant : Colors.grey.shade600);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
