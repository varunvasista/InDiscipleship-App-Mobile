import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/repositories/journal_repository.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';

class CheckInReflectionCard extends ConsumerStatefulWidget {
  const CheckInReflectionCard({super.key});

  @override
  ConsumerState<CheckInReflectionCard> createState() =>
      CheckInReflectionCardState();
}

class CheckInReflectionCardState extends ConsumerState<CheckInReflectionCard> {
  late TextEditingController _reflectionController;
  bool _hasLocalEdit = false;

  String get value => _reflectionController.text;

  @override
  void initState() {
    super.initState();
    _reflectionController = TextEditingController();
  }

  @override
  void dispose() {
    _reflectionController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final session = ref.read(activeLessonSessionProvider);
    final progress = session.userProgress;
    if (progress == null) {
      throw StateError('Lesson progress is unavailable.');
    }
    final profile = await ref.read(profileProvider.future);
    final uid = journalOwnerUid(
      progressUid: progress.uid,
      isTeaching: session.isTeaching,
      currentUsername:
          ref.read(sharedPreferencesProvider).getString('current_username'),
    );
    if (uid == null) {
      throw StateError('The journal owner is unavailable.');
    }
    final familyId = journalFamilyId(
      teachingFamilyId: session.teachingFamilyId,
      discipleFamilyId: profile.elijahFamilyId,
    );
    if (journalRequiresFamilyScope(
          isTeaching: session.isTeaching,
          isMentorControlled: profile.isMentorControlled,
          journeyType: progress.journeyType,
        ) &&
        familyId == null) {
      throw StateError('The connected family is unavailable.');
    }
    final familyName = familyId == null
        ? null
        : ref
            .read(elijahFamilyDetailsStreamProvider(familyId))
            .value
            ?.familyName;
    await ref.read(journalRepositoryProvider).saveJournalDraft(
          uid: uid,
          week: progress.currentWeek,
          day: progress.currentDay,
          reflection: value.trim(),
          type: 'check_in',
          familyId: familyId,
          familyName: familyName,
        );
    if (mounted) setState(() => _hasLocalEdit = false);
  }

  void _onChanged(String value) {
    if (!_hasLocalEdit) setState(() => _hasLocalEdit = true);
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final session = ref.watch(activeLessonSessionProvider);
    final profile = ref.watch(profileProvider).value;

    final progress = session.userProgress;
    final familyId = journalFamilyId(
      teachingFamilyId: session.teachingFamilyId,
      discipleFamilyId: profile?.elijahFamilyId,
    );
    final requiresFamilyScope = journalRequiresFamilyScope(
      isTeaching: session.isTeaching,
      isMentorControlled: profile?.isMentorControlled ?? false,
      journeyType: progress?.journeyType,
    );
    final uid = progress == null
        ? null
        : journalOwnerUid(
            progressUid: progress.uid,
            isTeaching: session.isTeaching,
            currentUsername: ref
                .watch(sharedPreferencesProvider)
                .getString('current_username'),
          );
    String currentValue = '';

    if (progress != null &&
        uid != null &&
        (!requiresFamilyScope || familyId != null)) {
      final journalAsync = ref.watch(journalDraftStreamProvider(
        journalDraftStreamKey(
          uid: uid,
          week: progress.currentWeek,
          day: progress.currentDay,
          type: 'check_in',
          familyId: familyId,
        ),
      ));

      currentValue = journalAsync.value?.reflection ?? '';
    }

    if (_reflectionController.text != currentValue && !_hasLocalEdit) {
      _reflectionController.text = currentValue;
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark
            ? theme.colorScheme.surfaceContainerHighest
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localization.checkInTitle,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  localization.checkInQuestion,
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(24),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 24.0),
                title: Text(
                  localization.optionalReflectionQuestions,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                iconColor: theme.colorScheme.onSurface,
                collapsedIconColor: theme.colorScheme.onSurface,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 24.0,
                      right: 24.0,
                      bottom: 16.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildQuestionText(
                          localization.checkInObstacleQuestion,
                          theme,
                        ),
                        const SizedBox(height: 4),
                        _buildQuestionText(
                          localization.checkInPresenceQuestion,
                          theme,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              left: 24.0,
              right: 24.0,
              bottom: 24.0,
            ),
            child: TextField(
              controller: _reflectionController,
              onChanged: _onChanged,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: localization.checkInReflectionHint,
                hintStyle: GoogleFonts.manrope(
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.5,
                  ),
                ),
                filled: true,
                fillColor:
                    isDark ? theme.colorScheme.surface : Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.5,
                    ),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.5,
                    ),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: AppColors.primaryGold,
                    width: 2,
                  ),
                ),
              ),
              style: GoogleFonts.manrope(color: theme.colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionText(String text, ThemeData theme) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
