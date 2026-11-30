import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/core/localization/locale_provider.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/core/widgets/app_header.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';

/// Screen allowing the user to select their discipleship journey path.
class JourneyPathSelectionScreen extends ConsumerWidget {
  const JourneyPathSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context)!;
    final mediaQuery = MediaQuery.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screenHeight = mediaQuery.size.height;
    final screenWidth = mediaQuery.size.width;

    final progressAsync = ref.watch(userProgressStreamProvider);
    final isLoadingProgress = progressAsync.isLoading;
    final hasCompletedProgram = progressAsync.value?.programCompleted ?? false;

    // Detect if we are on Desktop/Web view size (width >= 1024)
    final isDesktopWeb = screenWidth >= 1024;

    // Responsive Spacings
    final logoToHeaderSpacing = (screenHeight * 0.03).clamp(16.0, 28.0);
    final headerToCardSpacing = (screenHeight * 0.04).clamp(20.0, 36.0);
    final cardToBottomSpacing = (screenHeight * 0.04).clamp(20.0, 36.0);
    final bottomSpacing = (screenHeight * 0.03).clamp(16.0, 32.0);

    // Build the page content column
    Widget buildContent() {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo Section (exactly matching specs and size from Language Selection)
                ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: 120, maxHeight: 120),
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Icon(
                          Icons.star_outline,
                          size: 80,
                          color: theme.colorScheme.primary,
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: logoToHeaderSpacing),

                // Welcome Heading
                Text(
                  localization.welcome,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                    height: 1.25,
                  ),
                ),
                SizedBox(height: headerToCardSpacing),

                // Main Card (Centered, with Max Width of 700)
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Container(
                      padding: const EdgeInsets.all(24.0),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Question Text
                          Text(
                            localization.haveYouCompletedJourney,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.manrope(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Option 1 Card
                          _OptionCard(
                            icon: Icons.check_circle_outline,
                            title: localization.yesCompleted,
                            subtitle: localization.continueToDashboard,
                            disabled: !hasCompletedProgram,
                            isLoading: isLoadingProgress,
                            onDisabledTap: () {
                              showDialog<void>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  icon: Icon(
                                    Icons.lock_outline_rounded,
                                    color: theme.colorScheme.primary,
                                    size: 32,
                                  ),
                                  title: Text(
                                    'Journey Not Yet Completed',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.manrope(
                                      fontWeight: FontWeight.w800,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  content: Text(
                                    'This option becomes available after you successfully complete the entire 12-week discipleship journey.\n\nPlease continue your current journey to unlock this option.',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.manrope(
                                      fontSize: 14,
                                      color: theme.colorScheme.onSurfaceVariant,
                                      height: 1.5,
                                    ),
                                  ),
                                  actionsAlignment: MainAxisAlignment.center,
                                  actions: [
                                    FilledButton(
                                      onPressed: () => Navigator.of(ctx).pop(),
                                      child: Text(
                                        'OK',
                                        style: GoogleFonts.manrope(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                            onTap: () async {
                              if (!hasCompletedProgram || isLoadingProgress) {
                                return;
                              }
                              final prefs = ref.read(sharedPreferencesProvider);
                              final username =
                                  prefs.getString('current_username') ?? '';
                              if (username.isNotEmpty) {
                                await ref
                                    .read(profileRepositoryProvider)
                                    .updateRole(
                                      username.toLowerCase(),
                                      'mentor',
                                    );
                                await ref
                                    .read(profileRepositoryProvider)
                                    .updateJourneyType(
                                      username.toLowerCase(),
                                      'with_mentor',
                                    );
                                ref.invalidate(profileProvider);
                              }
                              if (context.mounted) {
                                context.push('/mentor-graduation');
                              }
                            },
                          ),
                          const SizedBox(height: 16),

                          // Option 2 Card
                          _OptionCard(
                            icon: Icons.explore_outlined,
                            title: localization.noGuidance,
                            subtitle: localization.findAMentor,
                            onTap: () async {
                              if (context.mounted) {
                                context.push('/need-mentor');
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const Spacer(),

            // Bottom Info Section
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: cardToBottomSpacing),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: theme.colorScheme.onSurfaceVariant,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        localization.helpsPersonalize,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: bottomSpacing),
              ],
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeader(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (isDesktopWeb) {
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 430),
                        child: SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: IntrinsicHeight(child: buildContent()),
                          ),
                        ),
                      ),
                    );
                  } else {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: IntrinsicHeight(child: buildContent()),
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Helper Option Card component.
class _OptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool disabled;
  final bool isLoading;

  /// Called when the card is tapped while in disabled state.
  final VoidCallback? onDisabledTap;

  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.disabled = false,
    this.isLoading = false,
    this.onDisabledTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isLocked = disabled && !isLoading;

    return Opacity(
      opacity: disabled || isLoading ? 0.6 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border:
              Border.all(color: theme.colorScheme.outlineVariant, width: 1.5),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            // Always tappable: disabled cards route to onDisabledTap (dialog)
            onTap: isLoading ? null : (disabled ? onDisabledTap : onTap),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 18.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Leading Icon in circular cream container
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF2C2514)
                              : const Color(0xFFFEF9E7),
                          shape: BoxShape.circle,
                        ),
                        child: isLoading
                            ? SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: theme.colorScheme.primary))
                            : Icon(isLocked ? Icons.lock_outline : icon,
                                color: theme.colorScheme.primary, size: 24),
                      ),
                      const SizedBox(width: 16),
                      // Text labels
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.manrope(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: GoogleFonts.manrope(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Trailing Arrow
                      Icon(
                        Icons.chevron_right,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
