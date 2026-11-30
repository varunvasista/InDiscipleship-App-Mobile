import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'onboarding_button.dart';
import 'onboarding_page_indicator.dart';

/// Reusable layout component shared by all 3 onboarding screens.
class OnboardingLayout extends StatelessWidget {
  final String imagePath;
  final String title;
  final String description;
  final int activeIndex;
  final String primaryButtonText;
  final VoidCallback onPrimaryPressed;
  final VoidCallback? onSkipPressed;

  const OnboardingLayout({
    super.key,
    required this.imagePath,
    required this.title,
    required this.description,
    required this.activeIndex,
    required this.primaryButtonText,
    required this.onPrimaryPressed,
    this.onSkipPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenHeight = constraints.maxHeight;
            // Scale factor to make spacing and sizing responsive on small screens
            final scale = (screenHeight / 800.0).clamp(0.75, 1.0);

            // Responsive spacings (following the master structure spacing system)
            final topSpacing = 24.0 * scale;
            final imageToTitleSpacing = 40.0 * scale;
            final titleToDescSpacing = 24.0 * scale;
            final descToIndicatorSpacing = 32.0 * scale;
            final indicatorToButtonSpacing = 48.0 * scale;
            final buttonToSkipSpacing = 24.0 * scale;
            final bottomSpacing = 24.0 * scale;

            // Responsive font sizes
            final titleFontSize = 28.0 * scale;
            final descFontSize = 15.0 * scale;
            final buttonFontSize = 15.0 * scale;

            // Responsive illustration container size
            final illustrationSize = 260.0 * scale;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: screenHeight),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(height: topSpacing),

                            // Top Section: Illustration + Heading + Description
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Cream circular container for the illustration
                                Container(
                                  width: illustrationSize,
                                  height: illustrationSize,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isDark
                                        ? const Color(0xFF2C2514)
                                        : const Color(0xFFFEF9E7),
                                  ),
                                  child: ClipOval(
                                    child: Image.asset(
                                      imagePath,
                                      fit: BoxFit.contain,
                                      alignment: Alignment.center,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Center(
                                          child: Icon(
                                            Icons.family_restroom,
                                            size: 80,
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                SizedBox(height: imageToTitleSpacing),

                                // Title (visually consistent style)
                                Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.manrope(
                                    fontSize: titleFontSize,
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.onSurface,
                                    height: 1.25,
                                  ),
                                ),
                                SizedBox(height: titleToDescSpacing),

                                // Description
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8.0,
                                  ),
                                  child: Text(
                                    description,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.manrope(
                                      fontSize: descFontSize,
                                      fontWeight: FontWeight.w400,
                                      color: theme.colorScheme.onSurfaceVariant,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const Spacer(),

                            // Bottom Section: Page indicator, Primary Button, Skip Button
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(height: descToIndicatorSpacing),

                                // Page Indicator
                                OnboardingPageIndicator(
                                  activeIndex: activeIndex,
                                ),
                                SizedBox(height: indicatorToButtonSpacing),

                                // Reusable Onboarding Button
                                OnboardingButton(
                                  text: primaryButtonText,
                                  onPressed: onPrimaryPressed,
                                  fontSize: buttonFontSize,
                                ),
                                if (onSkipPressed != null) ...[
                                  SizedBox(height: buttonToSkipSpacing),
                                  // Skip Button (identical across all screens)
                                  TextButton(
                                    onPressed: onSkipPressed!,
                                    child: Text(
                                      AppLocalizations.of(context)!.skip,
                                      style: GoogleFonts.manrope(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                        fontSize: buttonFontSize,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                                SizedBox(height: bottomSpacing),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
