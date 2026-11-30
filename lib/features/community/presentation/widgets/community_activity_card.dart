import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/community_colors.dart';

class CommunityActivityCard extends StatelessWidget {
  final Widget content;
  final String timeAgo;
  final IconData icon;
  final Color iconColor;
  final Color iconBackgroundColor;
  final bool showDivider;

  const CommunityActivityCard({
    super.key,
    required this.content,
    required this.timeAgo,
    required this.icon,
    required this.iconColor,
    required this.iconBackgroundColor,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBackgroundColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    content,
                    const SizedBox(height: 6),
                    Text(
                      timeAgo,
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(
            color: CommunityColors.divider,
            height: 1,
            thickness: 1,
          ),
      ],
    );
  }
}
