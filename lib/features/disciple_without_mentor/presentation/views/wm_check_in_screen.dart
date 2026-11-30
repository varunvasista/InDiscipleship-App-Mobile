import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/core/navigation/navigation_helper.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/progress_tracker.dart';
import '../../../../common/widgets/app_bottom_navigation.dart';
import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';
import 'package:indiscipleship/features/lesson_flow/shared/presentation/widgets/lesson_app_bar.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';

class WithoutMentorCheckInScreen extends ConsumerStatefulWidget {
  const WithoutMentorCheckInScreen({super.key});

  @override
  ConsumerState<WithoutMentorCheckInScreen> createState() =>
      _WithoutMentorCheckInScreenState();
}

class _WithoutMentorCheckInScreenState
    extends ConsumerState<WithoutMentorCheckInScreen> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: const LessonAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            const ProgressTracker(activeStageIndex: 0), // 0 is Check In
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 24.0,
                ),
                child: Column(
                  children: [
                    Container(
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
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Check In',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'What did Jesus help you do with yesterday\'s Challenge?',
                            style: GoogleFonts.manrope(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 24),
                          InkWell(
                            onTap: () {
                              setState(() {
                                _isExpanded = !_isExpanded;
                              });
                            },
                            child: Row(
                              children: [
                                Text(
                                  'Optional Reflection Questions',
                                  style: GoogleFonts.manrope(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  _isExpanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  size: 20,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ],
                            ),
                          ),
                          if (_isExpanded) ...[
                            const SizedBox(height: 12),
                            Text(
                              'Did you face any specific obstacles?\nHow did you sense God\'s presence?',
                              style: GoogleFonts.manrope(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _buildBottomAction(context, localization),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(
        currentIndex: 2,
      ), // Matching the image which highlights Today
    );
  }

  Widget _buildBottomAction(
    BuildContext context,
    AppLocalizations localization,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Consumer(
        builder: (context, ref, child) {
          return ElevatedButton(
            onPressed: () async {
              final session = ref.watch(activeLessonSessionProvider);

              final progress = session.userProgress;
              if (progress != null) {
                await session.controller.completeStage(
                  uid: progress.uid,
                  lessonId: progress.currentLessonId,
                  stage: LessonStage.checkIn,
                  week: progress.currentWeek,
                  day: progress.currentDay,
                  journeyType: progress.journeyType,
                );
              }
              if (context.mounted) {
                NavigationHelper.pushLessonRoute(
                  context,
                  isTeaching: false,
                  routePath: '/wm-connect',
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
                borderRadius: BorderRadius.circular(
                  28,
                ), // Pill shape matching design
              ),
              elevation: 0,
            ),
            child: Text(
              localization.markCompleteAndContinue,
              style: GoogleFonts.manrope(
                  fontSize: 16, fontWeight: FontWeight.w700),
            ),
          );
        },
      ),
    );
  }
}
