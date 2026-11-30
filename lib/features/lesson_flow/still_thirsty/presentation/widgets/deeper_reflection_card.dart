import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/repositories/journal_repository.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';

class DeeperReflectionCard extends ConsumerStatefulWidget {
  const DeeperReflectionCard({super.key});

  @override
  ConsumerState<DeeperReflectionCard> createState() =>
      DeeperReflectionCardState();
}

class DeeperReflectionCardState extends ConsumerState<DeeperReflectionCard> {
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

  Future<void> save({
    String? ownerUid,
    int? week,
    int? day,
    String? familyId,
    String? familyName,
  }) async {
    final progress = ownerUid == null || week == null || day == null
        ? ref.read(activeLessonSessionProvider).userProgress
        : null;
    if (progress == null && (ownerUid == null || week == null || day == null)) {
      throw StateError('Lesson progress is unavailable.');
    }

    final uid = ownerUid ??
        journalOwnerUid(
          progressUid: progress!.uid,
          isTeaching: ref.read(activeLessonSessionProvider).isTeaching,
          currentUsername:
              ref.read(sharedPreferencesProvider).getString('current_username'),
        );
    if (uid == null) {
      throw StateError('The journal owner is unavailable.');
    }
    final entryWeek = week ?? progress!.currentWeek;
    final entryDay = day ?? progress!.currentDay;
    await ref.read(journalRepositoryProvider).saveJournalDraft(
          uid: uid,
          week: entryWeek,
          day: entryDay,
          reflection: value.trim(),
          type: 'deeper_reflection',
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
          type: 'deeper_reflection',
          familyId: familyId,
        ),
      ));

      currentValue = journalAsync.value?.reflection ?? '';
    }

    if (_reflectionController.text != currentValue && !_hasLocalEdit) {
      _reflectionController.text = currentValue;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localization.deeperReflectionQuestion,
          style: GoogleFonts.manrope(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _reflectionController,
          onChanged: _onChanged,
          maxLines: null,
          minLines: 6, // Approximate 160px
          style: GoogleFonts.manrope(
            fontSize: 15,
            color: theme.colorScheme.onSurface,
          ),
          decoration: InputDecoration(
            hintText: localization.deeperReflectionHint,
            hintStyle: GoogleFonts.manrope(
              fontSize: 15,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: theme.colorScheme.primary,
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.all(20),
          ),
        ),
      ],
    );
  }
}
