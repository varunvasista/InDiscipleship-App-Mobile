import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
// import 'package:indiscipleship/providers/lesson_provider.dart';

class WelcomeCard extends ConsumerWidget {
  const WelcomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    final profileAsyncValue = ref.watch(profileProvider);
    // final lessonAsyncValue = ref.watch(currentLessonProvider);
    // final lessonMessage = lessonAsyncValue.when(
    //   data: (lesson) {
    //     final verseOfTheDay = lesson?.verseOfTheDay.trim() ?? '';
    //      return verseOfTheDay.isNotEmpty
    //         ? verseOfTheDay
    //         : localization.welcomeMessage;
    //   },
    //   loading: () => localization.welcomeMessage,
    //   error: (_, __) => localization.welcomeMessage,
    // );

    // Simple greeting logic
    final hour = DateTime.now().hour;
    String greeting = localization.goodMorning;
    if (hour >= 12 && hour < 17) {
      greeting = localization.goodAfternoon;
    } else if (hour >= 17) {
      greeting = localization.goodEvening;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      padding: const EdgeInsets.all(32.0),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outlineVariant,
          width: 2.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          profileAsyncValue.when(
            data: (profile) {
              final fullName = profile.fullName;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$greeting,',
                    style: GoogleFonts.manrope(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                      height: 1.2,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    fullName.isNotEmpty
                        ? '${fullName[0].toUpperCase()}${fullName.substring(1)}'
                        : 'Guest',
                    style: GoogleFonts.manrope(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                      height: 1.2,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              );
            },
            loading: () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                    width: 150,
                    height: 28,
                    color: theme.colorScheme.surfaceContainerHighest),
                const SizedBox(height: 4),
                Container(
                    width: 120,
                    height: 28,
                    color: theme.colorScheme.surfaceContainerHighest),
              ],
            ),
            error: (e, st) => Text(
              'Welcome',
              style: GoogleFonts.manrope(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
                height: 1.2,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            // lessonMessage,
            localization.welcomeMessage,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
