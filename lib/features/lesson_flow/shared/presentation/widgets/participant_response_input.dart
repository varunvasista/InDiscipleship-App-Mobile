import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';

class ParticipantResponseInput extends ConsumerStatefulWidget {
  final String section; // 'connect', 'discover', 'challenge'
  final int index;

  const ParticipantResponseInput({
    super.key,
    required this.section,
    required this.index,
  });

  @override
  ConsumerState<ParticipantResponseInput> createState() =>
      ParticipantResponseInputState();
}

class ParticipantResponseInputState
    extends ConsumerState<ParticipantResponseInput> {
  late TextEditingController _controller;
  bool _hasLocalEdit = false;

  String get value => _controller.text;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    if (!_hasLocalEdit) setState(() => _hasLocalEdit = true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final session = ref.watch(activeLessonSessionProvider);
    final progress = session.userProgress;

    // Determine if submitted and get current value
    bool isSubmitted = false;
    String currentValue = '';

    if (progress != null) {
      final currentProgress = ref
          .watch(lessonProgressStreamProvider(
            '${progress.uid}_${progress.currentLessonId}_${progress.journeyType}',
          ))
          .value;
      isSubmitted = currentProgress?.submitted ?? false;

      if (currentProgress != null) {
        List<String> list;
        if (widget.section == 'connect') {
          list = currentProgress.connectAnswers;
        } else if (widget.section == 'discover') {
          list = currentProgress.discoverAnswers;
        } else {
          list = currentProgress.challengeAnswers;
        }

        if (list.length > widget.index) {
          currentValue = list[widget.index];
        }
      }
    }

    // Update text if it's different from what user is currently typing
    // (e.g. from network sync or initial load)
    if (_controller.text != currentValue && !_hasLocalEdit) {
      _controller.text = currentValue;
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12.0),
      child: TextField(
        controller: _controller,
        onChanged: _onChanged,
        enabled: !isSubmitted,
        maxLines: null,
        minLines: 2,
        style: GoogleFonts.manrope(
          fontSize: 15,
          color: theme.colorScheme.onSurface,
        ),
        decoration: InputDecoration(
          hintText: 'Type your answer here...',
          hintStyle: GoogleFonts.manrope(
            fontSize: 15,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
          filled: true,
          fillColor: isDark
              ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)
              : theme.colorScheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.primaryGold,
            ),
          ),
        ),
      ),
    );
  }
}
