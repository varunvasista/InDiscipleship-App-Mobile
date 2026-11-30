import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/core/navigation/navigation_helper.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/progress_tracker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/providers/lesson_provider.dart';
import 'package:indiscipleship/repositories/journal_repository.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_app_bar.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_unavailable_view.dart';
import 'package:indiscipleship/features/lesson_flow/shared/utils/lesson_content_formatter.dart';

class WithoutMentorDiscoverScreen extends ConsumerStatefulWidget {
  const WithoutMentorDiscoverScreen({super.key});

  @override
  ConsumerState<WithoutMentorDiscoverScreen> createState() =>
      _WithoutMentorDiscoverScreenState();
}

class _WithoutMentorDiscoverScreenState
    extends ConsumerState<WithoutMentorDiscoverScreen> {
  bool _isReflectionExpanded = false;
  bool _isSessionNotesExpanded = true;
  late TextEditingController _notesController;
  bool _hasLocalNotesEdit = false;
  // bool _showNotesError = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _onNotesChanged(String value) {
    setState(() {
      _hasLocalNotesEdit = true;
      // if (value.trim().isNotEmpty) _showNotesError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final lessonAsync = ref.watch(currentLessonProvider);

    final session = ref.watch(activeLessonSessionProvider);

    final progress = session.userProgress;
    String currentValue = '';

    if (progress != null) {
      final journalAsync = ref.watch(journalDraftStreamProvider(
          '${progress.uid}_${progress.currentWeek}_${progress.currentDay}_discover_notes'));

      currentValue = journalAsync.value?.reflection ?? '';
    }

    if (_notesController.text != currentValue && !_hasLocalNotesEdit) {
      _notesController.text = currentValue;
    }

    return Scaffold(
      appBar: const LessonAppBar(),
      body: SafeArea(
        child: lessonAsync.when(
          data: (lesson) {
            if (lesson == null) {
              return LessonUnavailableView(
                onRefresh: () {
                  ref.invalidate(userProgressStreamProvider);
                  ref.invalidate(currentLessonProvider);
                },
              );
            }

            final questions = lesson.discover.isEmpty
                ? [
                    localization.discoverQuestion1,
                    localization.discoverQuestion2,
                    localization.discoverQuestion3,
                  ]
                : lesson.discover;

            return Column(
              children: [
                const ProgressTracker(activeStageIndex: 2), // 2 is Discover
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 24.0,
                    ),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color:
                            theme.cardTheme.color ?? theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.shadow
                                .withValues(alpha: 0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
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
                                  'Discover',
                                  style: GoogleFonts.manrope(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'SCRIPTURE REFERENCE',
                                  style: GoogleFonts.manrope(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: theme.colorScheme.onSurfaceVariant,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  'Use the scripture reading to focus your intentions and internal reflection as you read the passage.',
                                  style: GoogleFonts.manrope(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: theme.colorScheme.onSurface,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 24),

                                // Scripture Box
                                Material(
                                  color: AppColors.primaryGold.withValues(
                                    alpha: 0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () => context.push(
                                      '/scripture-reader',
                                      extra: lesson,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            lesson.bibleVerse,
                                            style: GoogleFonts.manrope(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                              color:
                                                  theme.colorScheme.onSurface,
                                              height: 1.6,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Divider(
                            height: 1,
                            thickness: 1,
                            color: theme.colorScheme.outlineVariant
                                .withValues(alpha: 0.5),
                          ),

                          // Reflection Questions Accordion
                          InkWell(
                            onTap: () {
                              setState(() {
                                _isReflectionExpanded = !_isReflectionExpanded;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24.0,
                                vertical: 20.0,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _isReflectionExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    size: 20,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Reflection Questions',
                                    style: GoogleFonts.manrope(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_isReflectionExpanded)
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 24.0,
                                right: 24.0,
                                bottom: 20.0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: questions
                                    .map(
                                      (q) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 16.0),
                                        child: Text(
                                          LessonContentFormatter.toPlainText(q),
                                          style: GoogleFonts.manrope(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                            color: theme.colorScheme.onSurface,
                                            height: 1.5,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),

                          Divider(
                            height: 1,
                            thickness: 1,
                            color: theme.colorScheme.outlineVariant
                                .withValues(alpha: 0.5),
                          ),

                          // Session Notes Accordion
                          InkWell(
                            onTap: () {
                              setState(() {
                                _isSessionNotesExpanded =
                                    !_isSessionNotesExpanded;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24.0,
                                vertical: 20.0,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _isSessionNotesExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    size: 20,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Session Notes',
                                    style: GoogleFonts.manrope(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          if (_isSessionNotesExpanded)
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 24.0,
                                right: 24.0,
                                bottom: 24.0,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: theme.colorScheme.outlineVariant
                                        .withValues(alpha: 0.5),
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: TextField(
                                  controller: _notesController,
                                  onChanged: _onNotesChanged,
                                  maxLines: 3,
                                  decoration: InputDecoration(
                                    hintText: AppLocalizations.of(
                                      context,
                                    )!
                                        .addNotesHint,
                                    // errorText: _showNotesError
                                    //     ? 'Session notes are required.'
                                    //     : null,
                                    hintStyle: GoogleFonts.manrope(
                                      color: theme.colorScheme.onSurfaceVariant
                                          .withValues(alpha: 0.7),
                                      fontSize: 14,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.all(16),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                _buildBottomAction(context, localization),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Error loading lesson"),
                ElevatedButton(
                  onPressed: () => ref.invalidate(currentLessonProvider),
                  child: const Text("Retry"),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomAction(
    BuildContext context,
    AppLocalizations localization,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
      decoration: const BoxDecoration(color: Colors.transparent),
      child: ElevatedButton(
        onPressed: _isSaving
            ? null
            : () async {
                if (_notesController.text.trim().isEmpty) {
                  setState(() {
                    // _showNotesError = true;
                    _isSessionNotesExpanded = true;
                  });
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('Please enter your session notes.'),
                      ),
                    );
                  return;
                }

                final session = ref.read(activeLessonSessionProvider);
                final progress = session.userProgress;
                if (progress == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Lesson progress is unavailable.'),
                    ),
                  );
                  return;
                }

                setState(() => _isSaving = true);
                try {
                  await ref.read(journalRepositoryProvider).saveJournalDraft(
                        uid: progress.uid,
                        week: progress.currentWeek,
                        day: progress.currentDay,
                        reflection: _notesController.text.trim(),
                        type: 'discover_notes',
                        lessonId: progress.currentLessonId,
                      );
                  await session.controller.completeStage(
                    uid: progress.uid,
                    lessonId: progress.currentLessonId,
                    stage: LessonStage.discover,
                    week: progress.currentWeek,
                    day: progress.currentDay,
                    journeyType: progress.journeyType,
                  );
                  if (!context.mounted) return;
                  _hasLocalNotesEdit = false;
                  // _showNotesError = false;
                  NavigationHelper.pushLessonRoute(
                    context,
                    isTeaching: false,
                    routePath: '/wm-challenge',
                    isReview: session.sessionType == LessonSessionType.review,
                    lessonId: progress.currentLessonId,
                  );
                } catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text('Could not save session notes: $error'),
                        ),
                      );
                  }
                } finally {
                  if (mounted) setState(() => _isSaving = false);
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGold,
          foregroundColor: AppColors.darkText,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          elevation: 0,
        ),
        child: _isSaving
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                localization.markCompleteAndContinue,
                style: GoogleFonts.manrope(
                    fontSize: 16, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}
