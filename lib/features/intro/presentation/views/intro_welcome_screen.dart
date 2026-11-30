import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/features/onboarding/presentation/widgets/onboarding_button.dart';
import 'package:indiscipleship/core/widgets/app_header.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import '../widgets/intro_video_player.dart';

/// Intro Video Screen shown after Login/Sign Up and before Journey Selection.
/// Navigation Flow: Login/Sign Up -> IntroWelcomeScreen -> JourneyPathSelectionScreen
class IntroWelcomeScreen extends ConsumerWidget {
  const IntroWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;

    // Detect if we are on Desktop/Tablet/Web view size
    final isLargeScreen = screenWidth >= 600;

    Widget buildContent() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 2. Center Logo Section
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120, maxHeight: 120),
              child: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.star_outline,
                    size: 48,
                    color: theme.colorScheme.primary,
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 3. Main Heading — "You Are Called" + "to Lead."
          Text(
            localization.introTitlePart1,
            style: GoogleFonts.manrope(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            localization.introTitlePart2,
            style: GoogleFonts.manrope(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: theme.colorScheme.primary,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),

          // 4. Description Text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              localization.introDescription,
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),

          // 5. "INTRODUCTORY VIDEO" label above the player
          Text(
            localization.introductoryVideo,
            style: GoogleFonts.manrope(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),

          // 6. Embedded Video Player (reusable IntroVideoPlayer widget)
          IntroVideoPlayer(videoId: localization.introVideoUrl),
          const SizedBox(height: 32),

          // 7. Primary CTA Button: BEGIN YOUR JOURNEY
          OnboardingButton(
            text: '${localization.beginYourJourney} →',
            fontSize: 15,
            onPressed: () async {
              final prefs = ref.read(sharedPreferencesProvider);
              await prefs.setBool('intro_video_watched', true);

              if (context.mounted) {
                final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
                context.go(isLoggedIn ? '/journey-selection' : '/login');
              }
            },
          ),
        ],
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeader(),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(
                      left: 24.0,
                      right: 24.0,
                      bottom: 24.0,
                    ),
                    child: isLargeScreen
                        ? Container(
                            padding: const EdgeInsets.all(32.0),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: isDark
                                      ? Colors.black.withValues(alpha: 0.2)
                                      : Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: buildContent(),
                          )
                        : buildContent(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
