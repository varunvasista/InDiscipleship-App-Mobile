import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

class MentorAnnouncementsCard extends StatelessWidget {
  const MentorAnnouncementsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                localization.announcementsTitle,
                style: GoogleFonts.manrope(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  localization.viewAllMessages,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: const Color(0xFFFACC15), // Yellow/Gold
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            localization.announcementsSubtitle,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),

          // Card 1
          _buildMessageCard(
            context: context,
            title: localization.newTrainingAvailable,
            subtitle: localization.trainingSubtitle,
            timeLabel: localization.hoursAgo2,
            bgColor: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFFFACC15).withValues(alpha: 0.1)
                : const Color(0xFFFFFBEB),
            borderColor: const Color(0xFFFDE68A),
          ),
          const SizedBox(height: 12),

          // Card 2
          _buildMessageCard(
            context: context,
            title: localization.communityPrayer,
            subtitle: localization.prayerSubtitle,
            timeLabel: localization.yesterday,
            bgColor: Theme.of(context).cardTheme.color ??
                Theme.of(context).colorScheme.surface,
            borderColor: Theme.of(context)
                .colorScheme
                .outlineVariant
                .withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String timeLabel,
    required Color bgColor,
    required Color borderColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Positioned(
            right: 0,
            top: 2,
            child: Text(
              timeLabel,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
