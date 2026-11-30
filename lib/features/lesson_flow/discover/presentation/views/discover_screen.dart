import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/core/navigation/navigation_helper.dart';
import 'package:indiscipleship/features/lesson_flow/shared/utils/lesson_content_formatter.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/progress_tracker.dart';
import 'package:indiscipleship/providers/lesson_provider.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';

import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_app_bar.dart';
import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';
import 'package:indiscipleship/features/profile/data/models/user_profile_model.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_unavailable_view.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/participant_response_input.dart';

import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/mentor_inline_response_review.dart';
import 'package:indiscipleship/repositories/journal_repository.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/mentor/providers/teaching_providers.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  bool _isReflectionExpanded = false;
  bool _isSessionNotesExpanded = true;
  late TextEditingController _notesController;
  bool _hasLocalNotesEdit = false;
  bool _showNotesError = false;
  bool _isSaving = false;
  final List<GlobalKey<ParticipantResponseInputState>> _answerKeys = [];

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
    if (!_hasLocalNotesEdit || (_showNotesError && value.trim().isNotEmpty)) {
      setState(() {
        _hasLocalNotesEdit = true;
        if (value.trim().isNotEmpty) _showNotesError = false;
      });
    }
  }

  Future<void> _saveNotes({
    required ActiveLessonSession session,
    required UserProfileModel profile,
  }) async {
    final progress = session.userProgress;
    if (progress == null) {
      throw StateError('Lesson progress is unavailable.');
    }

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
          reflection: _notesController.text.trim(),
          type: 'discover_notes',
          lessonId: progress.currentLessonId,
          familyId: familyId,
          familyName: familyName,
        );
    _hasLocalNotesEdit = false;
  }

  Future<void> _saveDiscoverAnswers(ActiveLessonSession session) async {
    if (session.isTeaching) return;
    final progress = session.userProgress;
    if (progress == null) {
      throw StateError('Lesson progress is unavailable.');
    }

    final progressKey =
        '${progress.uid}_${progress.currentLessonId}_${progress.journeyType}';
    final currentProgress = session.lessonProgress ??
        ref.read(lessonProgressStreamProvider(progressKey)).value;
    final hasAnswerInputs = _answerKeys.any((key) => key.currentState != null);
    if (currentProgress == null && !hasAnswerInputs) return;
    if (currentProgress?.submitted == true) {
      throw StateError('These lesson responses have already been submitted.');
    }

    final answers =
        List<String>.from(currentProgress?.discoverAnswers ?? const []);
    while (answers.length < _answerKeys.length) {
      answers.add('');
    }
    for (var index = 0; index < _answerKeys.length; index++) {
      final value = _answerKeys[index].currentState?.value;
      if (value != null) answers[index] = value;
    }

    await ref.read(userProgressRepositoryProvider).saveLessonResponseDraft(
          uid: progress.uid,
          lessonId: progress.currentLessonId,
          journeyType: progress.journeyType,
          discoverAnswers: answers,
        );
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final lessonAsync = ref.watch(currentLessonProvider);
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
    String currentNotes = '';

    if (progress != null &&
        uid != null &&
        (!requiresFamilyScope || familyId != null)) {
      final journalAsync = ref.watch(journalDraftStreamProvider(
        journalDraftStreamKey(
          uid: uid,
          week: progress.currentWeek,
          day: progress.currentDay,
          type: 'discover_notes',
          familyId: familyId,
          legacyUid: progress.uid,
        ),
      ));
      currentNotes = journalAsync.value?.reflection ?? '';
    }

    if (_notesController.text != currentNotes && !_hasLocalNotesEdit) {
      _notesController.text = currentNotes;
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
            if (_answerKeys.length > questions.length) {
              _answerKeys.removeRange(questions.length, _answerKeys.length);
            }
            while (_answerKeys.length < questions.length) {
              _answerKeys.add(GlobalKey<ParticipantResponseInputState>());
            }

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
                                children: questions.asMap().entries.map(
                                  (entry) {
                                    final int index = entry.key;
                                    final String q = entry.value;
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 24.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            LessonContentFormatter.toPlainText(
                                                q),
                                            style: GoogleFonts.manrope(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                              color:
                                                  theme.colorScheme.onSurface,
                                              height: 1.5,
                                            ),
                                          ),
                                          if (!ref
                                              .watch(
                                                  activeLessonSessionProvider)
                                              .isTeaching)
                                            ParticipantResponseInput(
                                              key: _answerKeys[index],
                                              section: 'discover',
                                              index: index,
                                            )
                                          else
                                            MentorInlineResponseReview(
                                              section: 'discover',
                                              index: index,
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                ).toList(),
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
                final session = ref.read(activeLessonSessionProvider);
                final progress = session.userProgress;
                if (_notesController.text.trim().isEmpty) {
                  setState(() {
                    _showNotesError = true;
                    _isSessionNotesExpanded = true;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please enter your session notes.')),
                  );
                  return;
                }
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
                  final UserProfileModel profile;
                  final cachedProfile = ref.read(profileProvider).value;
                  if (cachedProfile != null) {
                    profile = cachedProfile;
                  } else {
                    profile = await ref.read(profileProvider.future);
                  }
                  if (!context.mounted) return;
                  final userProgressController =
                      ref.read(userProgressControllerProvider.notifier);
                  final teachingState = session.isTeaching
                      ? ref.read(teachingLessonStateProvider.notifier)
                      : null;
                  await Future.wait<void>([
                    _saveDiscoverAnswers(session),
                    _saveNotes(session: session, profile: profile),
                  ]);
                  if (session.isTeaching) {
                    teachingState!.completeStage(LessonStage.discover);
                  } else if (session.sessionType == LessonSessionType.active) {
                    await userProgressController.completeStage(
                      uid: progress.uid,
                      lessonId: progress.currentLessonId,
                      stage: LessonStage.discover,
                      week: progress.currentWeek,
                      day: progress.currentDay,
                      journeyType: progress.journeyType,
                      isMentorControlled: profile.isMentorControlled,
                    );
                  }
                } catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            'Could not save Discover responses or session notes: $error',
                          ),
                        ),
                      );
                  }
                  return;
                } finally {
                  if (mounted) setState(() => _isSaving = false);
                }
                if (context.mounted) {
                  _showNotesError = false;
                  final prefix =
                      progress.journeyType == 'without_mentor' ? '/wm-' : '/';
                  final routePath = '${prefix}challenge';

                  NavigationHelper.pushLessonRoute(
                    context,
                    isTeaching: session.isTeaching,
                    routePath: routePath,
                    familyId: session.teachingFamilyId,
                    isReview: session.sessionType == LessonSessionType.review,
                    lessonId: session.userProgress?.currentLessonId,
                  );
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
