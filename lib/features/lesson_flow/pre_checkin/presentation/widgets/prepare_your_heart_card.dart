import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import 'package:indiscipleship/repositories/journal_repository.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';

class PrepareYourHeartCard extends ConsumerStatefulWidget {
  final String title;
  final String content1;
  final String content2;
  final String prayerTitle;
  final String prayerHint;

  const PrepareYourHeartCard({
    super.key,
    required this.title,
    required this.content1,
    required this.content2,
    required this.prayerTitle,
    required this.prayerHint,
  });

  @override
  ConsumerState<PrepareYourHeartCard> createState() =>
      _PrepareYourHeartCardState();
}

class _PrepareYourHeartCardState extends ConsumerState<PrepareYourHeartCard> {
  late TextEditingController _prayerController;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _prayerController = TextEditingController();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _prayerController.dispose();
    super.dispose();
  }

  void _onPrayerChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 1000), () {
      _saveDraft(value);
    });
  }

  Future<void> _saveDraft(String value) async {
    final session = ref.read(activeLessonSessionProvider);
    final progress = session.userProgress;
    if (progress == null) return;

    final repo = ref.read(journalRepositoryProvider);
    await repo.saveJournalDraft(
      uid: progress.uid,
      week: progress.currentWeek,
      day: progress.currentDay,
      reflection: value,
      type: 'prayer_request',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = ref.watch(activeLessonSessionProvider);
    final progress = session.userProgress;
    String currentPrayer = '';

    if (progress != null) {
      final journalAsync = ref.watch(journalDraftStreamProvider(
          '${progress.uid}_${progress.currentWeek}_${progress.currentDay}_prayer_request'));
      currentPrayer = journalAsync.value?.reflection ?? '';
    }

    if (_prayerController.text != currentPrayer &&
        !(_debounce?.isActive ?? false)) {
      _prayerController.text = currentPrayer;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.content1,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.content2,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            widget.prayerTitle,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _prayerController,
            onChanged: _onPrayerChanged,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: widget.prayerHint,
              hintStyle: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.5,
                ),
              ),
              filled: true,
              fillColor: theme.colorScheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.primaryGold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
