import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/repositories/journal_repository.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';

class ReflectionCard extends ConsumerStatefulWidget {
  final int? week;
  final int? day;

  const ReflectionCard({super.key, this.week, this.day});

  @override
  ConsumerState<ReflectionCard> createState() => _ReflectionCardState();
}

class _ReflectionCardState extends ConsumerState<ReflectionCard> {
  final TextEditingController _reflectionController = TextEditingController();
  bool _isSaving = false;
  bool _hasLocalEdit = false;
  bool _savedAndCleared = false;

  Future<void> _saveReflection() async {
    final reflection = _reflectionController.text.trim();
    if (reflection.isEmpty) {
      _showSaveResult('Please enter what God spoke to you today.');
      return;
    }

    final session = ref.read(activeLessonSessionProvider);
    final progress = session.userProgress;
    if (progress == null) {
      _showSaveResult(
          'Could not save reflection: user progress is unavailable.');
      return;
    }
    final uid = journalOwnerUid(
      progressUid: progress.uid,
      isTeaching: session.isTeaching,
      currentUsername:
          ref.read(sharedPreferencesProvider).getString('current_username'),
    );
    if (uid == null) {
      _showSaveResult('Could not save reflection: account is unavailable.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref.read(journalRepositoryProvider).saveJournalDraft(
            uid: uid,
            week: widget.week ?? progress.currentWeek,
            day: widget.day ?? progress.currentDay,
            reflection: reflection,
            type: 'daily_completion',
          );
      if (mounted) {
        _reflectionController.clear();
        _hasLocalEdit = false;
        _savedAndCleared = true;
        _showSaveResult('Reflection saved.');
      }
    } catch (error, stackTrace) {
      developer.log(
        'Failed to save daily completion reflection',
        name: 'ReflectionCard',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) _showSaveResult('Could not save reflection: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showSaveResult(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _reflectionController.dispose();
    super.dispose();
  }

  void _onReflectionChanged(String value) {
    _hasLocalEdit = true;
    _savedAndCleared = false;
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final session = ref.watch(activeLessonSessionProvider);
    final progress = session.userProgress;
    final week = widget.week ?? progress?.currentWeek;
    final day = widget.day ?? progress?.currentDay;
    final uid = progress == null
        ? null
        : journalOwnerUid(
            progressUid: progress.uid,
            isTeaching: session.isTeaching,
            currentUsername: ref
                .watch(sharedPreferencesProvider)
                .getString('current_username'),
          );
    String currentReflection = '';

    if (uid != null && week != null && day != null) {
      final journalAsync = ref.watch(
          journalDraftStreamProvider('${uid}_${week}_${day}_daily_completion'));
      currentReflection = journalAsync.value?.reflection ?? '';
    }

    if (_reflectionController.text != currentReflection &&
        !_hasLocalEdit &&
        !_savedAndCleared) {
      _reflectionController.text = currentReflection;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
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
          Text(
            localization.dailyCompletionReflectionLabel.toUpperCase(),
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            localization.dailyCompletionReflectionQuestion,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _reflectionController,
            onChanged: _onReflectionChanged,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: localization.dailyCompletionReflectionHint,
              hintStyle: GoogleFonts.manrope(
                fontSize: 14,
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.6,
                ),
              ),
              filled: true,
              fillColor: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.3,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
            style: GoogleFonts.manrope(
              fontSize: 15,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveReflection,
              child: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(localization.saveChanges),
            ),
          ),
        ],
      ),
    );
  }
}
