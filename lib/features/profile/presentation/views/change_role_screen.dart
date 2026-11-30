import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

class ChangeRoleScreen extends ConsumerWidget {
  const ChangeRoleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;

    final profileAsync = ref.watch(userProfileStreamProvider);
    final profile = profileAsync.value;
    final currentJourneyType = profile?.journeyType ?? 'without_mentor';

    final lessonProgressAsync = ref.watch(currentLessonProgressStreamProvider);
    final lessonProgress = lessonProgressAsync.value;

    final isLessonInProgress = lessonProgress != null &&
        lessonProgress.completedStages > 0 &&
        lessonProgress.completedStages < lessonProgress.totalStages;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          localization.changeRole,
          style: GoogleFonts.manrope(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isLessonInProgress) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded,
                          color: theme.colorScheme.error),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          localization.finishLessonWarning,
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
              _RoleCard(
                title: localization.withMentorRole,
                description: localization.withMentorDescription,
                isActive: profile?.role == 'disciple' &&
                    currentJourneyType == 'with_mentor',
                isDisabled: isLessonInProgress,
                onSelect: () async {
                  final username = profile?.username ?? '';
                  if (username.isNotEmpty) {
                    await ref
                        .read(profileRepositoryProvider)
                        .updateRole(username.toLowerCase(), 'disciple');
                    await ref.read(profileRepositoryProvider).updateJourneyType(
                        username.toLowerCase(), 'with_mentor');
                    ref.invalidate(profileProvider);
                  }
                  if (context.mounted) {
                    context.push('/find-mentor');
                  }
                },
              ),
              const SizedBox(height: 16),
              _RoleCard(
                title: localization.withoutMentorRole,
                description: localization.withoutMentorDescription,
                isActive: profile?.role == 'disciple' &&
                    currentJourneyType == 'without_mentor',
                isDisabled: isLessonInProgress,
                onSelect: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(
                        localization.leaveMentorTitle,
                        style: GoogleFonts.manrope(fontWeight: FontWeight.bold),
                      ),
                      content: Text(
                        localization.leaveMentorDescription,
                        style: GoogleFonts.manrope(),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(localization.cancelButton,
                              style: GoogleFonts.manrope(
                                  fontWeight: FontWeight.bold)),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: FilledButton.styleFrom(
                              backgroundColor: theme.colorScheme.error),
                          child: Text(localization.leaveMentorButton,
                              style: GoogleFonts.manrope(
                                  fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    final prefs = ref.read(sharedPreferencesProvider);
                    final username = prefs.getString('current_username') ?? '';
                    if (username.isNotEmpty) {
                      await ref
                          .read(profileRepositoryProvider)
                          .updateRole(username.toLowerCase(), 'disciple');
                      await ref
                          .read(profileRepositoryProvider)
                          .switchJourneyToWithoutMentor(username.toLowerCase());
                      await prefs.setString('journey_type', 'without_mentor');
                      ref.invalidate(profileProvider);
                      ref.invalidate(userProgressStreamProvider);
                      if (context.mounted) {
                        context.go('/wm-dashboard');
                      }
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String description;
  final bool isActive;
  final bool isDisabled;
  final VoidCallback onSelect;

  const _RoleCard({
    required this.title,
    required this.description,
    required this.isActive,
    required this.isDisabled,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: isActive
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.3)
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
            width: isActive ? 2.0 : 1.5),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: (isActive || isDisabled) ? null : onSelect,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    if (isActive)
                      Row(
                        children: [
                          Icon(Icons.check_circle,
                              color: theme.colorScheme.primary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            localization.currentRole,
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      )
                    else
                      FilledButton(
                        onPressed: isDisabled ? null : onSelect,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          minimumSize: const Size(0, 36),
                        ),
                        child: Text(
                          localization.selectButton,
                          style:
                              GoogleFonts.manrope(fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  description,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
