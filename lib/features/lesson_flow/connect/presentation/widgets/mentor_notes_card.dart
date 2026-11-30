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

class MentorNotesCard extends ConsumerStatefulWidget {
  final String? title;
  const MentorNotesCard({super.key, this.title});

  @override
  ConsumerState<MentorNotesCard> createState() => MentorNotesCardState();
}

class MentorNotesCardState extends ConsumerState<MentorNotesCard> {
  final _notesController = TextEditingController();
  bool _hasLocalEdit = false;

  String get value => _notesController.text;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final notes = value.trim();
    if (notes.isEmpty) {
      throw StateError('Notes cannot be empty.');
    }

    final session = ref.read(activeLessonSessionProvider);
    final progress = session.userProgress;
    if (progress == null) {
      throw StateError('Lesson progress is unavailable.');
    }
    final profile = await ref.read(profileProvider.future);
    final journalUid = journalOwnerUid(
      progressUid: progress.uid,
      isTeaching: session.isTeaching,
      currentUsername:
          ref.read(sharedPreferencesProvider).getString('current_username'),
    );
    if (journalUid == null) {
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
          uid: journalUid,
          week: progress.currentWeek,
          day: progress.currentDay,
          reflection: notes,
          type: 'connect_notes',
          lessonId: progress.currentLessonId,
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
    final journalUid = progress == null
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
        journalUid != null &&
        (!requiresFamilyScope || familyId != null)) {
      final journalAsync = ref.watch(journalDraftStreamProvider(
        journalDraftStreamKey(
          uid: journalUid,
          week: progress.currentWeek,
          day: progress.currentDay,
          type: 'connect_notes',
          familyId: familyId,
          legacyUid: progress.uid,
        ),
      ));

      currentValue = journalAsync.value?.reflection ?? '';
    }

    if (_notesController.text != currentValue && !_hasLocalEdit) {
      _notesController.text = currentValue;
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title ?? localization.mentorNotes,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 1.0,
                  ),
                ),
                Icon(
                  Icons.edit_outlined,
                  color: theme.colorScheme.onSurfaceVariant,
                  size: 20,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              left: 24.0,
              right: 24.0,
              bottom: 24.0,
            ),
            child: TextField(
              controller: _notesController,
              onChanged: _onChanged,
              maxLines: null,
              minLines: 6,
              decoration: InputDecoration(
                hintText: localization.mentorNotesHint,
                hintStyle: GoogleFonts.manrope(
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.5,
                  ),
                  height: 1.5,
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
              style: GoogleFonts.manrope(
                color: theme.colorScheme.onSurface,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
