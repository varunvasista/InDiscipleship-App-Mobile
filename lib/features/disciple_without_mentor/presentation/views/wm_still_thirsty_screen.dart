import 'package:flutter/material.dart';
import 'dart:developer' as developer;
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/progress_tracker.dart';

import 'package:indiscipleship/features/lesson_flow/still_thirsty/presentation/widgets/scripture_verse_card.dart';

import 'package:indiscipleship/features/lesson_flow/still_thirsty/presentation/widgets/deeper_reflection_card.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';
import 'package:indiscipleship/providers/lesson_provider.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_app_bar.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_unavailable_view.dart';
import 'package:indiscipleship/features/user_progress/data/models/lesson_completion_result.dart';
import 'package:indiscipleship/repositories/journal_repository.dart';

class WithoutMentorStillThirstyScreen extends ConsumerStatefulWidget {
  const WithoutMentorStillThirstyScreen({super.key});

  @override
  ConsumerState<WithoutMentorStillThirstyScreen> createState() =>
      _WithoutMentorStillThirstyScreenState();
}

class _WithoutMentorStillThirstyScreenState
    extends ConsumerState<WithoutMentorStillThirstyScreen> {
  final _reflectionKey = GlobalKey<DeeperReflectionCardState>();
  String? _selectedVerse;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor = theme.colorScheme.surface;

    final lessonAsync = ref.watch(currentLessonProvider);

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

            final verses = lesson.stillThirsty.isEmpty
                ? [
                    localization.scriptureMatthew1624,
                    localization.scriptureMatthew281820,
                    localization.scriptureJohn1335,
                    localization.scriptureJohn158,
                  ]
                : lesson.stillThirsty;

            return Column(
              children: [
                const ProgressTracker(
                    activeStageIndex: 4), // Still Thirsty is 4
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 24.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hero Section
                        Center(
                          child: Column(
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color:
                                      Colors.lightBlue.withValues(alpha: 0.1),
                                ),
                                child: Icon(
                                  Icons.water_drop_outlined,
                                  color: Colors.lightBlue.shade300,
                                  size: 32,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                localization.stillThirstyTitle,
                                style: GoogleFonts.merriweather(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                localization.stillThirstySubtitle,
                                style: GoogleFonts.manrope(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Today's Scripture Section
                        _buildSectionTitle(localization.todayScripture, theme),
                        const SizedBox(height: 16),
                        ...verses.map((verse) {
                          return ScriptureVerseCard(
                            reference: verse,
                            isSelected: _selectedVerse == verse,
                            onTap: () => setState(() => _selectedVerse = verse),
                          );
                        }),
                        const SizedBox(height: 32),

                        // Deeper Reflection Section
                        _buildSectionTitle(
                            localization.deeperReflection, theme),
                        const SizedBox(height: 16),
                        DeeperReflectionCard(key: _reflectionKey),
                        const SizedBox(height: 40),
                        // Finish Session Button
                        _buildBottomAction(
                          context,
                          ref,
                          localization,
                          isDark,
                          backgroundColor,
                        ),
                      ],
                    ),
                  ),
                ),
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

  Widget _buildSectionTitle(String title, ThemeData theme) {
    return Text(
      title,
      style: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: theme.colorScheme.onSurfaceVariant,
        letterSpacing: 1.0,
      ),
    );
  }

  Widget _buildBottomAction(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations localization,
    bool isDark,
    Color backgroundColor,
  ) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: backgroundColor,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () async {
          if (_reflectionKey.currentState?.value.trim().isNotEmpty != true) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please enter your deeper reflection.'),
              ),
            );
            return;
          }
          final progress = ref.read(userProgressStreamProvider).value;
          if (progress == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Lesson progress is unavailable.'),
              ),
            );
            return;
          }
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const Center(
              child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.primaryGold),
              ),
            ),
          );

          LessonCompletionResult? completionResult;
          try {
            if (_selectedVerse != null) {
              await ref.read(journalRepositoryProvider).saveJournalDraft(
                    uid: progress.uid,
                    week: progress.currentWeek,
                    day: progress.currentDay,
                    reflection: _selectedVerse!,
                    type: 'still_thirsty_verse',
                  );
            }
            await _reflectionKey.currentState!.save(
              ownerUid: progress.uid,
              week: progress.currentWeek,
              day: progress.currentDay,
            );
            completionResult = await ref
                .read(userProgressControllerProvider.notifier)
                .completeStage(
                  uid: progress.uid,
                  lessonId: progress.currentLessonId,
                  stage: LessonStage.stillThirsty,
                  week: progress.currentWeek,
                  day: progress.currentDay,
                  journeyType: progress.journeyType,
                );
          } catch (e, st) {
            developer.log('Failed to save Still Thirsty responses',
                error: e, stackTrace: st);
            if (context.mounted) {
              Navigator.of(context, rootNavigator: true).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Could not save your responses: $e')),
              );
            }
            return;
          }
          if (!context.mounted) return;

          Navigator.of(context, rootNavigator: true).pop();
          context.push(
            '/wm-daily-completion?week=${progress.currentWeek}&day=${progress.currentDay}',
            extra: completionResult,
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGold,
          foregroundColor: theme.colorScheme.onPrimary,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              localization.finishTodaysSession,
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.check_circle_outline, size: 20),
          ],
        ),
      ),
    );
  }
}
