import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

class AppHeader extends StatelessWidget {
  final String? title;
  final bool showBackButton;
  final bool showHelpIcon;
  final VoidCallback? onBackPressed;

  const AppHeader({
    super.key,
    this.title,
    this.showBackButton = false,
    this.showHelpIcon = false,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 48, bottom: 24, left: 16, right: 16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (showBackButton)
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: theme.colorScheme.onSurface,
                ),
                onPressed: () {
                  if (onBackPressed != null) {
                    onBackPressed!();
                  } else {
                    if (context.canPop()) {
                      context.pop();
                    }
                  }
                },
              ),
            ),
          Text(
            title ?? 'In Discipleship',
            style: GoogleFonts.manrope(
              fontWeight: FontWeight.w900,
              fontSize: 16,
              color: theme.colorScheme.onSurface,
              letterSpacing: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          if (showHelpIcon)
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: Icon(
                  Icons.help_outline,
                  color: theme.colorScheme.onSurface,
                ),
                onPressed: () {},
              ),
            ),
        ],
      ),
    );
  }
}
