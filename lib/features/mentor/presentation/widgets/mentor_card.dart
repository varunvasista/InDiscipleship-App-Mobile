import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import '../../domain/models/mentor_model.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';

class MentorCard extends ConsumerWidget {
  final MentorModel mentor;

  const MentorCard({
    super.key,
    required this.mentor,
  });

  String _translateRole(String role, AppLocalizations loc) {
    if (role.toLowerCase().contains('senior')) return loc.roleSenior;
    if (role.toLowerCase().contains('peer')) return loc.rolePeer;
    return role;
  }

  String _translateLanguage(String language, AppLocalizations loc) {
    switch (language.toLowerCase()) {
      case 'english':
        return loc.languageEnglish;
      case 'telugu':
        return loc.languageTelugu;
      case 'hindi':
        return loc.languageHindi;
      case 'spanish':
        return loc.languageSpanish;
      case 'french':
        return loc.languageFrench;
      default:
        return language;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;

    final profileAsync = ref.watch(userProfileStreamProvider);

    final profile = profileAsync.value;

    debugPrint(
        'DEBUG MentorCard [${mentor.name}]: mentorConnected=${profile?.mentorConnected}, profileMentorId=${profile?.mentorId}, mentorId=${mentor.id}');

    final isConnectedToThisMentor = profile?.mentorConnected == true &&
        ((profile?.mentorId != null &&
                profile!.mentorId!.toLowerCase() == mentor.id.toLowerCase()) ||
            (profile?.mentorName != null &&
                profile!.mentorName!.toLowerCase() ==
                    mentor.name.toLowerCase()));

    String buttonText = localization.viewProfile;
    bool isButtonDisabled = false;
    IconData? buttonIcon;

    if (isConnectedToThisMentor) {
      buttonText = localization.statusConnected;
      isButtonDisabled = true;
      buttonIcon = Icons.check_circle;
    }

    final isSelected = buttonText == localization.statusConnected;

    final languageText = mentor.languageKeys.isEmpty
        ? ''
        : mentor.languageKeys
            .map((l) => _translateLanguage(l, localization))
            .join(', ');

    final experienceText = mentor.yearsOfExperience == 0
        ? '0 ${localization.yrsExp}'
        : '${mentor.yearsOfExperience} ${localization.yrsExp}';

    final translatedRole = _translateRole(mentor.roleKey, localization);

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.5,
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.outlineVariant,
          width: isSelected ? 2.0 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.brightness == Brightness.dark
                ? Colors.black.withValues(alpha: 0.2)
                : Colors.black.withValues(alpha: 0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.2,
                ),
                child: Text(
                  mentor.name.substring(0, 1),
                  style: GoogleFonts.manrope(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: mentor.isOnline
                        ? const Color(0xFF10B981)
                        : const Color(0xFF9CA3AF),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.colorScheme.surface,
                      width: 4,
                    ),
                  ),
                ),
              ),
              if (isSelected)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.verified,
                    color: theme.colorScheme.primary,
                    size: 24,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Text(
              languageText,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            mentor.name,
            style: GoogleFonts.manrope(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            '$translatedRole • $experienceText',
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: mentor.isOnline
                  ? const Color(0xFF10B981).withValues(alpha: 0.1)
                  : const Color(0xFF9CA3AF).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: mentor.isOnline
                        ? const Color(0xFF10B981)
                        : const Color(0xFF9CA3AF),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  mentor.isOnline
                      ? localization.statusOnline
                      : localization.statusOffline,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: mentor.isOnline
                        ? const Color(0xFF10B981)
                        : const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56, // Fixed button height
            child: ElevatedButton(
              onPressed: isButtonDisabled
                  ? null
                  : () {
                      context.push('/mentor-details/${mentor.id}');
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                disabledBackgroundColor:
                    theme.colorScheme.surfaceContainerHighest,
                disabledForegroundColor: theme.colorScheme.onSurfaceVariant,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (buttonIcon != null) ...[
                    Icon(buttonIcon, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    buttonText,
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
