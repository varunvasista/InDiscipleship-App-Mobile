import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/core/navigation/navigation_helper.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/progress_tracker.dart';

import 'package:indiscipleship/features/lesson_flow/challenge/presentation/widgets/challenge_prompt_card.dart';
import 'package:indiscipleship/features/lesson_flow/challenge/presentation/widgets/participant_response_card.dart';
import 'package:indiscipleship/features/lesson_flow/challenge/presentation/widgets/participant_responses_section.dart';

import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/providers/lesson_provider.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_app_bar.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_unavailable_view.dart';
import 'package:indiscipleship/features/lesson_flow/challenge/data/models/participant_response_model.dart';
import 'package:indiscipleship/features/lesson_flow/challenge/data/repositories/participant_response_repository.dart';
import 'package:indiscipleship/features/lesson_flow/challenge/providers/participant_response_providers.dart';

class ChallengeScreen extends ConsumerStatefulWidget {
  const ChallengeScreen({super.key});

  @override
  ConsumerState<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends ConsumerState<ChallengeScreen> {
  ParticipantResponse _selectedResponse = ParticipantResponse.none;
  bool _showResponseError = false;
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor = theme.colorScheme.surface;

    final lessonAsync = ref.watch(currentLessonProvider);
    final session = ref.watch(activeLessonSessionProvider);

    final familyId = session.teachingFamilyId;
    final membersAsync = familyId != null
        ? ref.watch(elijahFamilyMembersProvider(familyId))
        : null;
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

            return Column(
              children: [
                const ProgressTracker(activeStageIndex: 3), // Challenge is 3
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 24.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Challenge Hero Section
                        Center(
                          child: Column(
                            children: [
                              Text(
                                localization.challengeTitle,
                                style: GoogleFonts.merriweather(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                localization.challengeSubtitle,
                                style: GoogleFonts.manrope(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Prompt Card
                        ChallengePromptCard(challenges: lesson.challenge),
                        const SizedBox(height: 40),

                        // Participant Responses Section (Mentor View)
                        if (session.isTeaching && membersAsync != null)
                          membersAsync.when(
                            data: (members) {
                              final disciples = members
                                  .where((m) =>
                                      m.role == 'disciple' &&
                                      m.mentorConnected &&
                                      m.elijahFamilyId == familyId)
                                  .toList();

                              if (disciples.isEmpty ||
                                  familyId == null ||
                                  session.userProgress == null) {
                                return const SizedBox.shrink();
                              }

                              return ParticipantResponsesSection(
                                familyId: familyId,
                                lessonId: session.userProgress!.currentLessonId,
                                week: session.userProgress!.currentWeek,
                                day: session.userProgress!.currentDay,
                                disciples: disciples,
                              );
                            },
                            loading: () {
                              debugPrint('MEMBERS LOADING (outer)');
                              return const Center(
                                  child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 24.0),
                                child: CircularProgressIndicator(),
                              ));
                            },
                            error: (error, _) =>
                                Text('Error loading disciples: $error'),
                          ),

                        if (!session.isTeaching) ...[
                          Text(
                            'YOUR RESPONSE',
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurfaceVariant,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ParticipantResponseCard(
                            name: 'You',
                            response: _selectedResponse !=
                                    ParticipantResponse.none
                                ? _selectedResponse
                                : _parseResponse(
                                    session.lessonProgress?.challengeResponse,
                                  ),
                            onChanged: (newResponse) {
                              setState(() {
                                _selectedResponse = newResponse;
                                _showResponseError = false;
                              });
                            },
                          ),
                          if (_showResponseError)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                'Please select Yes, Maybe, or No.',
                                style: GoogleFonts.manrope(
                                  fontSize: 12,
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ),
                        ],

                        const SizedBox(height: 40),
                        // Bottom Action Area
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

  ParticipantResponse _parseResponse(String? value) {
    switch (value) {
      case 'yes':
        return ParticipantResponse.yes;
      case 'maybe':
        return ParticipantResponse.maybe;
      case 'no':
        return ParticipantResponse.no;
      default:
        return ParticipantResponse.none;
    }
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton(
            onPressed: _isSaving
                ? null
                : () async {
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
                    var saveStep = 'loading your profile';
                    var isMentorControlled = false;
                    try {
                      final userProgressController = !session.isTeaching &&
                              session.sessionType == LessonSessionType.active
                          ? ref.read(userProgressControllerProvider.notifier)
                          : null;
                      final userProgressRepository =
                          ref.read(userProgressRepositoryProvider);
                      final participantResponseRepository =
                          ref.read(participantResponseRepositoryProvider);
                      if (!session.isTeaching) {
                        final profile = await ref.read(profileProvider.future);
                        if (!context.mounted) return;
                        isMentorControlled = profile.isMentorControlled;
                        final familyId = profile.elijahFamilyId ?? '';
                        final selectedResponse =
                            _selectedResponse != ParticipantResponse.none
                                ? _selectedResponse
                                : _parseResponse(
                                    session.lessonProgress?.challengeResponse,
                                  );
                        if (selectedResponse == ParticipantResponse.none) {
                          setState(() => _showResponseError = true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please select Yes, Maybe, or No before continuing.',
                              ),
                            ),
                          );
                          return;
                        }

                        saveStep = 'saving your response';
                        await userProgressRepository.saveLessonResponseDraft(
                          uid: progress.uid,
                          lessonId: progress.currentLessonId,
                          journeyType: progress.journeyType,
                          challengeResponse: selectedResponse.name,
                        );

                        if (profile.uid.isEmpty) {
                          throw StateError(
                            'Could not identify the signed-in student.',
                          );
                        }
                        saveStep = 'saving your Challenge response';
                        await participantResponseRepository.saveResponse(
                          ParticipantResponseModel(
                            id: ParticipantResponseRepository.documentIdFor(
                              familyId: familyId,
                              lessonId: progress.currentLessonId,
                              discipleId: profile.uid,
                            ),
                            familyId: familyId,
                            lessonId: progress.currentLessonId,
                            week: progress.currentWeek,
                            day: progress.currentDay,
                            stage: 'challenge',
                            discipleId: profile.uid,
                            discipleName: profile.fullName,
                            response: selectedResponse,
                            reflection: '',
                            submittedAt: DateTime.now(),
                            updatedAt: DateTime.now(),
                          ),
                        );
                      }

                      saveStep = 'completing the Challenge stage';
                      if (userProgressController != null) {
                        await userProgressController.completeStage(
                          uid: progress.uid,
                          lessonId: progress.currentLessonId,
                          stage: LessonStage.challenge,
                          week: progress.currentWeek,
                          day: progress.currentDay,
                          journeyType: progress.journeyType,
                          isMentorControlled: isMentorControlled,
                        );
                      } else {
                        await session.controller.completeStage(
                          uid: progress.uid,
                          lessonId: progress.currentLessonId,
                          stage: LessonStage.challenge,
                          week: progress.currentWeek,
                          day: progress.currentDay,
                          journeyType: progress.journeyType,
                        );
                      }
                      if (context.mounted) {
                        final prefix = progress.journeyType == 'without_mentor'
                            ? '/wm-'
                            : '/';
                        final routePath = '${prefix}still-thirsty';

                        NavigationHelper.pushLessonRoute(
                          context,
                          isTeaching: session.isTeaching,
                          routePath: routePath,
                          familyId: session.teachingFamilyId,
                          isReview:
                              session.sessionType == LessonSessionType.review,
                          lessonId: session.userProgress?.currentLessonId,
                        );
                      }
                    } catch (error, stackTrace) {
                      developer.log(
                        'Challenge response save failed while $saveStep.',
                        name: 'ChallengeScreen',
                        error: error,
                        stackTrace: stackTrace,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Could not continue while $saveStep: $error'),
                          ),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _isSaving = false);
                    }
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
            child: _isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    localization.continueToStillThirsty,
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => context.pop(),
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.onSurface,
              minimumSize: const Size(double.infinity, 56),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              localization.backToDiscover,
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
