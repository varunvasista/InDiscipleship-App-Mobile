import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/core/localization/locale_provider.dart';
import 'package:indiscipleship/features/onboarding/presentation/widgets/onboarding_button.dart';
import 'package:indiscipleship/providers/onboarding_page_provider.dart';
import 'package:indiscipleship/features/onboarding/presentation/widgets/onboarding_page_indicator.dart';

/// Single Onboarding Screen using PageView.builder to navigate through 3 pages.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentPage = ref.watch(onboardingPageProvider);
    final isDark = theme.brightness == Brightness.dark;
    final localization = AppLocalizations.of(context)!;

    // Localized onboarding pages content
    final onboardingPages = [
      {
        "image": "assets/images/onboarding_illustration.png",
        "title": localization.leadYourHome,
        "description": localization.leadYourHomeDesc,
      },
      {
        "image": "assets/images/onboarding_illustration_two.png",
        "title": localization.growTogether,
        "description": localization.growTogetherDesc,
      },
      {
        "image": "assets/images/onboarding_illustration_three.png",
        "title": localization.familyToMovement,
        "description":
            '${localization.familyToMovementDesc}\n\n${localization.becomeLightBearer}',
      },
    ];

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenHeight = constraints.maxHeight;
            // Scale factor to make spacing and sizing responsive on small screens
            final scale = (screenHeight / 800.0).clamp(0.75, 1.0);

            // Responsive spacings
            final topSpacing = 24.0 * scale;
            final imageToTitleSpacing = 80.0 * scale;
            final titleToDescSpacing = 16.0 * scale;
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: topSpacing),

                      // Swipeable Content Area
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          onPageChanged: (index) {
                            ref
                                .read(onboardingPageProvider.notifier)
                                .setState(index);
                          },
                          itemCount: onboardingPages.length,
                          itemBuilder: (context, index) {
                            final page = onboardingPages[index];
                            return SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Cream circular background container for image illustration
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
                                        page["image"]!,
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

                                  // Page Title
                                  Text(
                                    page["title"]!,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.manrope(
                                      fontSize: titleFontSize,
                                      fontWeight: FontWeight.w700,
                                      color: theme.colorScheme.onSurface,
                                      height: 1.25,
                                    ),
                                  ),
                                  SizedBox(height: titleToDescSpacing),

                                  // Page Description
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0,
                                    ),
                                    child: Text(
                                      page["description"]!,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.manrope(
                                        fontSize: descFontSize,
                                        fontWeight: FontWeight.w400,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                      // Static bottom controls section
                      SizedBox(height: descToIndicatorSpacing),

                      // Dot indicators (updates automatically based on active page index)
                      OnboardingPageIndicator(activeIndex: currentPage),
                      SizedBox(height: indicatorToButtonSpacing),

                      // Continue / Get Started button
                      OnboardingButton(
                        text: currentPage == 2
                            ? localization.getStarted
                            : localization.continueText,
                        onPressed: () async {
                          if (currentPage < 2) {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          } else {
                            final prefs = ref.read(sharedPreferencesProvider);
                            await prefs.setBool('onboarding_completed', true);
                            if (context.mounted) {
                              context.go('/intro-video');
                            }
                          }
                        },
                        fontSize: buttonFontSize,
                      ),

                      // Skip Button
                      SizedBox(height: buttonToSkipSpacing),
                      Opacity(
                        opacity: currentPage < 2 ? 1.0 : 0.0,
                        child: IgnorePointer(
                          ignoring: currentPage >= 2,
                          child: TextButton(
                            onPressed: () async {
                              final prefs = ref.read(sharedPreferencesProvider);
                              await prefs.setBool('onboarding_completed', true);
                              if (context.mounted) {
                                context.go('/intro-video');
                              }
                            },
                            child: Text(
                              localization.skip,
                              style: GoogleFonts.manrope(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: buttonFontSize,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: bottomSpacing),
                    ],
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
