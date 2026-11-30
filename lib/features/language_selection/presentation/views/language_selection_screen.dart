import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/localization/locale_provider.dart';
import '../controllers/language_selection_controller.dart';
import 'package:country_flags/country_flags.dart';

DropdownMenuItem<String> _buildDropdownItem(
  BuildContext context,
  String value,
  String text,
  String countryCode,
) {
  return DropdownMenuItem<String>(
    value: value,
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CountryFlag.fromCountryCode(
            countryCode,
            height: 24,
            width: 24,
          ),
        ),
        const SizedBox(width: 12),
        Text(text),
      ],
    ),
  );
}

/// Language Selection Screen allowing users to pick their language.
class LanguageSelectionScreen extends ConsumerWidget {
  final bool isStandalone;
  const LanguageSelectionScreen({super.key, this.isStandalone = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final selectedLanguage = ref.watch(languageSelectionProvider);
    final deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;

    return Scaffold(
      body: Stack(
        children: [
          // Background subtle gold gradient at the top
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    theme.colorScheme.primary.withValues(
                      alpha: isDark ? 0.08 : 0.10,
                    ),
                    theme.colorScheme.primary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),

          // Dashed circular background pattern (Gold from theme, 20% opacity)
          Positioned.fill(
            child: Opacity(
              opacity: isDark ? 0.10 : 0.20,
              child: CustomPaint(
                painter: DashedCirclePainter(color: theme.colorScheme.primary),
              ),
            ),
          ),

          // Main Screen Scrollable Content
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                double maxWidth;
                if (constraints.maxWidth < 600) {
                  maxWidth = constraints.maxWidth;
                } else if (constraints.maxWidth < 1024) {
                  maxWidth = 600;
                } else {
                  maxWidth = 700;
                }

                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24.0,
                            vertical: 20.0,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Top Section: Logo + Header Texts
                              Column(
                                children: [
                                  const SizedBox(height: 30),

                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                        maxWidth: 120, maxHeight: 120),
                                    child: Image.asset(
                                      'assets/images/logo.png',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(height: 32),

                                  // Title: Welcome to InDiscipleship
                                  Text(
                                    AppLocalizations.of(context)!.welcome,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.manrope(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w800, // ExtraBold
                                      color: theme.colorScheme.onSurface,
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Description
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    )!
                                        .welcomeDescription,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.manrope(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400, // Regular
                                      color: theme.colorScheme.onSurfaceVariant,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),

                              // Middle Section: Language Selection Card
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 32.0,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(24.0),
                                  decoration: BoxDecoration(
                                    color: theme
                                        .colorScheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.4),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.03,
                                        ),
                                        blurRadius: 20,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.language,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(height: 12),
                                      // Card Title
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        )!
                                            .chooseLanguage,
                                        style: GoogleFonts.manrope(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 4),

                                      // Device Detected Subtitle
                                      Text(
                                        '${AppLocalizations.of(context)!.deviceDetected.toUpperCase()} ${_getDetectedLanguage(deviceLocale)}',
                                        style: GoogleFonts.manrope(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF64748B),
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                      const SizedBox(height: 8),

                                      // Custom styled Dropdown Container
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? Colors.black.withValues(
                                                  alpha: 0.2,
                                                )
                                              : const Color(0xFFF8FAFC),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: theme
                                                .colorScheme.outlineVariant,
                                            width: 1,
                                          ),
                                        ),
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton<String>(
                                            value: selectedLanguage,
                                            isExpanded: true,
                                            icon: Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              color: theme.colorScheme.primary,
                                            ),
                                            dropdownColor: theme.colorScheme
                                                .surfaceContainerHighest,
                                            style: GoogleFonts.manrope(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                              color:
                                                  theme.colorScheme.onSurface,
                                            ),
                                            onChanged: (String? newValue) {
                                              if (newValue != null) {
                                                ref
                                                    .read(
                                                      languageSelectionProvider
                                                          .notifier,
                                                    )
                                                    .changeLanguage(newValue);
                                              }
                                            },
                                            items: [
                                              _buildDropdownItem(
                                                  context,
                                                  'English',
                                                  AppLocalizations.of(context)!
                                                      .english,
                                                  'US'),
                                              _buildDropdownItem(
                                                  context,
                                                  'Spanish',
                                                  AppLocalizations.of(context)!
                                                      .spanish,
                                                  'ES'),
                                              _buildDropdownItem(
                                                  context,
                                                  'French',
                                                  AppLocalizations.of(context)!
                                                      .french,
                                                  'FR'),
                                              _buildDropdownItem(
                                                  context,
                                                  'Hindi',
                                                  AppLocalizations.of(context)!
                                                      .hindi,
                                                  'IN'),
                                              _buildDropdownItem(
                                                  context,
                                                  'Telugu',
                                                  AppLocalizations.of(context)!
                                                      .telugu,
                                                  'IN'),
                                              _buildDropdownItem(
                                                  context,
                                                  'Portuguese',
                                                  AppLocalizations.of(context)!
                                                      .portuguese,
                                                  'PT'),
                                              _buildDropdownItem(
                                                  context,
                                                  'German',
                                                  AppLocalizations.of(context)!
                                                      .german,
                                                  'DE'),
                                              _buildDropdownItem(
                                                  context,
                                                  'Italian',
                                                  AppLocalizations.of(context)!
                                                      .italian,
                                                  'IT'),
                                              _buildDropdownItem(
                                                  context,
                                                  'Korean',
                                                  AppLocalizations.of(context)!
                                                      .korean,
                                                  'KR'),
                                              _buildDropdownItem(
                                                  context,
                                                  'Japanese',
                                                  AppLocalizations.of(context)!
                                                      .japanese,
                                                  'JP'),
                                              _buildDropdownItem(
                                                  context,
                                                  'Chinese',
                                                  AppLocalizations.of(context)!
                                                      .chinese,
                                                  'CN'),
                                              _buildDropdownItem(
                                                  context,
                                                  'Arabic',
                                                  AppLocalizations.of(context)!
                                                      .arabic,
                                                  'SA'),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Bottom Section: Continue Button + Caption
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Full-width Continue Button
                                  ElevatedButton(
                                    onPressed: () async {
                                      if (selectedLanguage.trim().isEmpty) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!
                                                  .pleaseSelectLanguage,
                                            ),
                                            duration: const Duration(
                                              seconds: 2,
                                            ),
                                          ),
                                        );
                                      } else {
                                        await ref
                                            .read(
                                              languageSelectionProvider
                                                  .notifier,
                                            )
                                            .changeLanguage(selectedLanguage);
                                        // Persist flag so language screen is shown only once
                                        await ref
                                            .read(sharedPreferencesProvider)
                                            .setBool(
                                              'language_selection_completed',
                                              true,
                                            );
                                        if (isStandalone) {
                                          if (context.mounted) {
                                            context.pop();
                                          }
                                        } else {
                                          if (context.mounted) {
                                            context.go('/onboarding');
                                          }
                                        }
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          theme.colorScheme.primary,
                                      foregroundColor:
                                          theme.colorScheme.onPrimary,
                                      elevation: 0,
                                      minimumSize: const Size.fromHeight(56),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Text(
                                      AppLocalizations.of(
                                        context,
                                      )!
                                          .getStartedArrow,
                                      style: GoogleFonts.manrope(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  // Bottom Caption: Supported in multiple languages
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    )!
                                        .availableLanguages,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.manrope(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom Painter to draw a very subtle dashed circular pattern in the background.
class DashedCirclePainter extends CustomPainter {
  final Color color;
  DashedCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final double centerX = size.width / 2;
    final double centerY =
        size.height * 0.35; // Center circles slightly above the middle

    // Draw three staggered dashed circles
    _drawDashedCircle(canvas, Offset(centerX, centerY), 90, paint);
    _drawDashedCircle(canvas, Offset(centerX, centerY), 170, paint);
    _drawDashedCircle(canvas, Offset(centerX, centerY), 250, paint);
  }

  void _drawDashedCircle(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    const double dashWidth = 5.0;
    const double gapWidth = 6.0;

    final double circumference = 2 * 3.1415926535 * radius;
    final int dashCount = (circumference / (dashWidth + gapWidth)).floor();

    for (int i = 0; i < dashCount; i++) {
      final double angle = (i * (dashWidth + gapWidth)) / radius;
      final double sweepAngle = dashWidth / radius;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        angle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

String _getDetectedLanguage(Locale locale) {
  return (appLanguageNames[locale.languageCode] ?? 'UNKNOWN').toUpperCase();
}
