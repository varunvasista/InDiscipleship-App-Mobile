import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import '../../../../l10n/app_localizations.dart';

class CapabilityMockData {
  final String titleKey;
  final String descKey;
  final IconData icon;

  const CapabilityMockData({
    required this.titleKey,
    required this.descKey,
    required this.icon,
  });
}

class NeedMentorScreen extends ConsumerWidget {
  const NeedMentorScreen({super.key});

  final List<CapabilityMockData> _mockCapabilities = const [
    CapabilityMockData(
      titleKey: 'benefit1Title',
      descKey: 'benefit1Desc',
      icon: Icons.groups_rounded,
    ),
    CapabilityMockData(
      titleKey: 'benefit2Title',
      descKey: 'benefit2Desc',
      icon: Icons.person_add_alt_1_rounded,
    ),
    CapabilityMockData(
      titleKey: 'benefit3Title',
      descKey: 'benefit3Desc',
      icon: Icons.map_rounded,
    ),
  ];

  String _getLocalizedTitle(String key, AppLocalizations l10n) {
    switch (key) {
      case 'benefit1Title':
        return l10n.benefit1Title;
      case 'benefit2Title':
        return l10n.benefit2Title;
      case 'benefit3Title':
        return l10n.benefit3Title;
      default:
        return key;
    }
  }

  String _getLocalizedDesc(String key, AppLocalizations l10n) {
    switch (key) {
      case 'benefit1Desc':
        return l10n.benefit1Desc;
      case 'benefit2Desc':
        return l10n.benefit2Desc;
      case 'benefit3Desc':
        return l10n.benefit3Desc;
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
          onPressed: () {
            if (context.canPop()) context.pop();
          },
        ),
        title: Text(
          l10n.needMentorHeader,
          style: GoogleFonts.manrope(
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 600;
          final paddingH = isWide ? constraints.maxWidth * 0.2 : 24.0;
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: paddingH, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Hero Image and Book Icon Stack
                // AspectRatio(
                //   aspectRatio: 1.75,
                //   child: Container(
                //     width: double.infinity,
                //     decoration: BoxDecoration(
                //       borderRadius: BorderRadius.circular(24),
                //       boxShadow: [
                //         BoxShadow(
                //           color: Colors.black.withValues(alpha: 0.05),
                //           blurRadius: 20,
                //           offset: const Offset(0, 10),
                //         ),
                //       ],
                //       image: const DecorationImage(
                //         image: AssetImage('assets/images/graduation_image.png'),
                //         fit: BoxFit.cover,
                //         alignment: Alignment.center,
                //       ),
                //     ),
                //   ),
                // ),
                const SizedBox(height: 12),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border:
                        Border.all(color: theme.colorScheme.surface, width: 4),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF2C2514)
                          : const Color(0xFFFEF9E7),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.menu_book_outlined,
                      color: theme.colorScheme.primary,
                      size: 32,
                    ),
                  ),
                ),

                // Main Heading
                Text(
                  l10n.needMentorTitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),

                const SizedBox(height: 12),

                // Description
                Text(
                  l10n.needMentorSubtitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(
                    fontSize: 16,
                    height: 1.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 32),

                // Capabilities Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark
                        ? theme.colorScheme.surfaceContainerHighest
                        : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.verified_outlined,
                            color: theme.colorScheme.primary,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.benefitsOfMentorTitle,
                              style: GoogleFonts.manrope(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      ..._mockCapabilities.asMap().entries.map((entry) {
                        final index = entry.key;
                        final cap = entry.value;
                        final isLast = index == _mockCapabilities.length - 1;
                        return Column(
                          children: [
                            _buildCapabilityRow(
                              icon: cap.icon,
                              title: _getLocalizedTitle(cap.titleKey, l10n),
                              description: _getLocalizedDesc(cap.descKey, l10n),
                              theme: theme,
                              isDark: isDark,
                            ),
                            if (!isLast)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16.0),
                                child: Divider(
                                  color: theme.colorScheme.outlineVariant,
                                  thickness: 1.5,
                                  height: 1,
                                ),
                              ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                Column(
                  children: [
                    // Primary CTA Button
                    SizedBox(
                      width: double.infinity,
                      child: Container(
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.3,
                              ),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () async {
                            final prefs = ref.read(sharedPreferencesProvider);
                            final username =
                                prefs.getString('current_username') ?? '';
                            if (username.isNotEmpty) {
                              await ref
                                  .read(profileRepositoryProvider)
                                  .updateJourneyType(
                                    username.toLowerCase(),
                                    'with_mentor',
                                  );
                              await prefs.setString(
                                'journey_type',
                                'with_mentor',
                              );
                              ref.invalidate(profileProvider);
                            }
                            if (context.mounted) {
                              context.push('/find-mentor');
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            l10n.yesNeedMentor,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: const Color(
                                0xFF131A29,
                              ), // Same as app_button dark color
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Secondary CTA Button
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        height: 60,
                        child: OutlinedButton(
                          onPressed: () async {
                            final profile = ref.read(profileProvider).value;
                            if (profile != null &&
                                (profile.userType == 'mentor' ||
                                    profile.hasCompletedJourney)) {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title:
                                      const Text('Journey Already Completed'),
                                  content: const Text(
                                    'Congratulations! You have already completed the 12-week discipleship journey and are now a Mentor / Light Bearer.\n\nThis account is now configured as a mentor account. If you wish to experience the disciple journey again, please create a new disciple account.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                      child: const Text('OK'),
                                    ),
                                  ],
                                ),
                              );
                              return;
                            }

                            final prefs = ref.read(sharedPreferencesProvider);
                            final username =
                                prefs.getString('current_username') ?? '';
                            if (username.isNotEmpty) {
                              await ref
                                  .read(profileRepositoryProvider)
                                  .updateJourneyType(
                                    username.toLowerCase(),
                                    'without_mentor',
                                  );
                              await prefs.setString(
                                'journey_type',
                                'without_mentor',
                              );
                              ref.invalidate(profileProvider);
                            }
                            if (context.mounted) {
                              context.go('/wm-dashboard');
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.colorScheme.onSurface,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            side: BorderSide(
                              color: theme.colorScheme.outlineVariant,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            l10n.noContinueAlone,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Footer Label
                Text(
                  l10n.mentorGraduationFooterLabel.toUpperCase(),
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.0,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCapabilityRow({
    required IconData icon,
    required String title,
    required String description,
    required ThemeData theme,
    required bool isDark,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2C2514) : const Color(0xFFFEF9E7),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: const Color(0xFFEAC151), // matching yellow
            size: 22,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  height: 1.4,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
