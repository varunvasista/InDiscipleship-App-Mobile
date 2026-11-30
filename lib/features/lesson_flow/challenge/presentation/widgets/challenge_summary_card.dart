import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

class ChallengeSummaryCard extends StatelessWidget {
  final int yesCount;
  final int maybeCount;
  final int noCount;

  const ChallengeSummaryCard({
    super.key,
    required this.yesCount,
    required this.maybeCount,
    required this.noCount,
  });

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localization.challengeResponses,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 24.0,
            runSpacing: 12.0,
            children: [
              _buildCountRow(
                '${localization.yesOption} \u2013 $yesCount',
                Colors.green,
              ),
              _buildCountRow(
                '${localization.maybeOption} \u2013 $maybeCount',
                AppColors.primaryGold,
              ),
              _buildCountRow(
                '${localization.noOption} \u2013 $noCount',
                Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCountRow(String text, Color color) {
    return Text(
      text,
      style: GoogleFonts.manrope(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }
}
