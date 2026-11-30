import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

class MentorGraduationScreen extends ConsumerWidget {
  const MentorGraduationScreen({super.key});

  final List<CapabilityMockData> _mockCapabilities = const [
    CapabilityMockData(
      titleKey: 'mentorGraduationCap1Title',
      descKey: 'mentorGraduationCap1Desc',
      icon: Icons.groups_rounded,
    ),
    CapabilityMockData(
      titleKey: 'mentorGraduationCap2Title',
      descKey: 'mentorGraduationCap2Desc',
      icon: Icons.person_add_alt_1_rounded,
    ),
    CapabilityMockData(
      titleKey: 'mentorGraduationCap3Title',
      descKey: 'mentorGraduationCap3Desc',
      icon: Icons.map_rounded,
    ),
  ];

  String _getLocalizedTitle(String key, AppLocalizations l10n) {
    switch (key) {
      case 'mentorGraduationCap1Title':
        return l10n.mentorGraduationCap1Title;
      case 'mentorGraduationCap2Title':
        return l10n.mentorGraduationCap2Title;
      case 'mentorGraduationCap3Title':
        return l10n.mentorGraduationCap3Title;
      default:
        return key;
    }
  }

  String _getLocalizedDesc(String key, AppLocalizations l10n) {
    switch (key) {
      case 'mentorGraduationCap1Desc':
        return l10n.mentorGraduationCap1Desc;
      case 'mentorGraduationCap2Desc':
        return l10n.mentorGraduationCap2Desc;
      case 'mentorGraduationCap3Desc':
        return l10n.mentorGraduationCap3Desc;
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          l10n.mentorGraduationHeader,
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
                // Hero Image and Celebration Icon Stack
                AspectRatio(
                  aspectRatio: 1.25,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color:
                              theme.colorScheme.shadow.withValues(alpha: 0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                      image: const DecorationImage(
                        image: AssetImage('assets/images/graduation_image.png'),
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color ?? theme.colorScheme.surface,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.shadow.withValues(alpha: 0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border:
                        Border.all(color: theme.colorScheme.surface, width: 4),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.brightness == Brightness.dark
                          ? const Color(0xFFFACC15).withValues(alpha: 0.1)
                          : const Color(0xFFFEF9E7),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.celebration_outlined,
                      color: theme.colorScheme.primary,
                      size: 32,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Main Heading
                Text(
                  l10n.mentorGraduationTitle,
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
                  l10n.mentorGraduationDesc,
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
                    color: theme.cardTheme.color ?? theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant
                          .withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.shadow.withValues(alpha: 0.03),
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
                              l10n.mentorGraduationCapabilitiesTitle,
                              style: GoogleFonts.manrope(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.onSurface,
                              ),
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
                              context: context,
                              icon: cap.icon,
                              title: _getLocalizedTitle(cap.titleKey, l10n),
                              description: _getLocalizedDesc(cap.descKey, l10n),
                            ),
                            if (!isLast)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16.0),
                                child: Divider(
                                  color: theme.colorScheme.outlineVariant
                                      .withValues(alpha: 0.5),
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

                Container(
                  width: double.infinity,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      final profile = ref.read(profileProvider).value;
                      if (profile != null &&
                          profile.mentorProfileCompleted == true) {
                        context.go('/mentor-home');
                      } else {
                        context.go('/update-mentor-profile');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.mentorGraduationCTA,
                          style: GoogleFonts.manrope(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.login_outlined,
                          color: theme.colorScheme.onPrimary,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Footer Label
                Text(
                  l10n.mentorGraduationFooterLabel.toUpperCase(),
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.0,
                    color: const Color(0xFF94A3B8),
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
    required BuildContext context,
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFFFACC15).withValues(alpha: 0.1)
                : const Color(0xFFFEF9E7),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: const Color(0xFFFACC15),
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
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  height: 1.4,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
