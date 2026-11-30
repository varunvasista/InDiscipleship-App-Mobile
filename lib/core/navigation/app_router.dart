import 'package:go_router/go_router.dart';
import 'package:indiscipleship/features/dashboard/presentation/views/notifications_screen.dart';

import 'package:indiscipleship/core/widgets/double_back_to_exit_wrapper.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/daily_completion/presentation/views/daily_completion_screen.dart';
import 'package:indiscipleship/features/daily_completion/presentation/views/review_today_journey_screen.dart';
import 'package:indiscipleship/features/dashboard/presentation/views/dashboard_screen.dart';
import 'package:indiscipleship/features/disciple_without_mentor/presentation/views/wm_challenge_screen.dart';
import 'package:indiscipleship/features/disciple_without_mentor/presentation/views/wm_check_in_screen.dart';
import 'package:indiscipleship/features/disciple_without_mentor/presentation/views/wm_connect_screen.dart';
import 'package:indiscipleship/features/disciple_without_mentor/presentation/views/wm_daily_completion_screen.dart';
import 'package:indiscipleship/features/disciple_without_mentor/presentation/views/wm_dashboard_screen.dart';
import 'package:indiscipleship/features/disciple_without_mentor/presentation/views/wm_discover_screen.dart';
import 'package:indiscipleship/features/disciple_without_mentor/presentation/views/wm_journey_progress_screen.dart';

import 'package:indiscipleship/features/disciple_without_mentor/presentation/views/wm_review_today_journey_screen.dart';
import 'package:indiscipleship/features/disciple_without_mentor/presentation/views/wm_season_screen.dart';
import 'package:indiscipleship/features/disciple_without_mentor/presentation/views/wm_still_thirsty_screen.dart';
import 'package:indiscipleship/features/disciple_without_mentor/presentation/views/wm_today_screen.dart';
import 'package:indiscipleship/features/journey_selection/presentation/views/need_mentor_screen.dart';
import 'package:indiscipleship/features/lesson_flow/challenge/presentation/views/challenge_screen.dart';
import 'package:indiscipleship/features/lesson_flow/check_in/presentation/views/check_in_screen.dart';
import 'package:indiscipleship/features/lesson_flow/connect/presentation/views/connect_screen.dart';
import 'package:indiscipleship/features/lesson_flow/discover/presentation/views/discover_screen.dart';
import 'package:indiscipleship/features/lesson_flow/discover/presentation/views/scripture_reader_screen.dart';
import 'package:indiscipleship/features/lesson_flow/pre_checkin/presentation/views/pre_checkin_screen.dart';
import 'package:indiscipleship/features/lesson_flow/still_thirsty/presentation/views/still_thirsty_screen.dart';
import 'package:indiscipleship/features/level/presentation/views/level_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/find_mentor_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/pending_mentor_request_screen.dart';
import 'package:indiscipleship/features/splash/presentation/views/splash_screen.dart';
import 'package:indiscipleship/features/onboarding/presentation/views/onboarding_screen.dart';
import 'package:indiscipleship/features/language_selection/presentation/views/language_selection_screen.dart';
import 'package:indiscipleship/features/intro/presentation/views/intro_welcome_screen.dart';
import 'package:indiscipleship/features/auth/presentation/views/auth_screen.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/mentor/providers/teaching_providers.dart';
import 'package:indiscipleship/features/mentor/domain/models/family_active_lesson_model.dart';
import 'package:indiscipleship/features/auth/presentation/views/security_questions_screen.dart';
import 'package:indiscipleship/features/auth/presentation/views/forgot_password_screen.dart';
import 'package:indiscipleship/features/auth/presentation/views/verify_security_questions_screen.dart';
import 'package:indiscipleship/features/auth/presentation/views/reset_password_screen.dart';
import 'package:indiscipleship/features/notifications/presentation/views/notification_permission_screen.dart';
import 'package:indiscipleship/features/notifications/presentation/views/reminder_settings_screen.dart';
import 'package:indiscipleship/features/profile/presentation/views/change_role_screen.dart';
import 'package:indiscipleship/features/journey_selection/presentation/views/journey_path_selection_screen.dart';
import 'package:indiscipleship/features/journey_selection/presentation/views/mentor_acceptance_screen.dart';
import 'package:indiscipleship/features/journey_selection/presentation/views/mentor_unavailable_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/mentor_graduation_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/elijah_families_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/elijah_family_details_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/elisha_people_screen.dart';
import 'package:indiscipleship/features/profile/presentation/views/profile_screen.dart';
import 'package:indiscipleship/features/journal/presentation/views/notes_screen.dart';
import 'package:indiscipleship/features/feedback/presentation/views/feedback_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/mentor_dashboard_profile_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/mentor_profile_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/disciple_profile_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/update_mentor_profile_screen.dart';
import 'package:indiscipleship/features/profile/presentation/views/edit_profile_screen.dart';
import 'package:indiscipleship/features/profile/presentation/views/app_information_screen.dart';
import 'package:indiscipleship/features/profile/presentation/views/help_support_screen.dart';
import 'package:indiscipleship/features/profile/presentation/views/faq_screen.dart';
import 'package:indiscipleship/features/dashboard/presentation/views/season_screen.dart';
import 'package:indiscipleship/features/community/presentation/views/community_screen.dart';
import 'package:indiscipleship/features/community/presentation/views/family_chat_screen.dart';
import 'package:indiscipleship/features/today/presentation/views/today_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/mentor_home_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/mentor_invites_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/mentor_community_management_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/mentor_disciple_timeline_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/mentor_disciple_level_screen.dart';
import 'package:indiscipleship/features/mentor/presentation/views/mentor_teach_screen.dart';
import 'package:indiscipleship/providers/lesson_provider.dart';
import 'package:indiscipleship/models/lesson_model.dart';
import 'package:flutter/material.dart';

import 'package:indiscipleship/features/lesson_flow/shared/providers/review_lesson_session_provider.dart';

/// Helper to wrap lesson screens in a ProviderScope if in review mode
Widget buildLessonRoute(
    BuildContext context, GoRouterState state, Widget child) {
  final reviewMode = state.uri.queryParameters['reviewMode'] == 'true';
  final lessonId = state.uri.queryParameters['lessonId'];

  if (reviewMode && lessonId != null) {
    return ProviderScope(
      overrides: [
        activeLessonSessionProvider.overrideWith(
          (ref) => ref.watch(reviewLessonSessionProvider(lessonId)),
        ),
      ],
      child: child,
    );
  }
  return child;
}

/// Minimal router setup for the splash screen.
final appRouter = GoRouter(
  initialLocation: '/',
  // Explicitly disable Flutter's route restoration — the app always
  // starts from the Splash screen which performs its own auth-aware redirect.
  restorationScopeId: null,
  routes: [
    GoRoute(
      path: '/',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/language-selection',
      name: 'language_selection',
      builder: (context, state) {
        final isStandalone = state.extra as bool? ?? false;
        return LanguageSelectionScreen(isStandalone: isStandalone);
      },
    ),
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/intro-video',
      name: 'intro-video',
      builder: (context, state) => const IntroWelcomeScreen(),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const AuthScreen(),
    ),
    GoRoute(
      path: '/notification-permission',
      name: 'notification-permission',
      builder: (context, state) {
        final isStandalone = state.extra as bool? ?? false;
        final nextRoute =
            state.uri.queryParameters['nextRoute'] ?? '/journey-selection';
        return NotificationPermissionScreen(
            isStandalone: isStandalone, nextRoute: nextRoute);
      },
    ),
    GoRoute(
      path: '/security-questions',
      name: 'security-questions',
      builder: (context, state) => const SecurityQuestionsScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      name: 'forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/forgot-password/verify',
      name: 'forgot-password-verify',
      builder: (context, state) {
        final username = state.uri.queryParameters['username'] ?? '';
        return VerifySecurityQuestionsScreen(username: username);
      },
    ),
    GoRoute(
      path: '/forgot-password/reset',
      builder: (context, state) {
        final username = state.uri.queryParameters['username'] ?? '';
        final token = state.uri.queryParameters['token'] ?? '';

        return ResetPasswordScreen(
          username: username,
          resetToken: token,
        );
      },
    ),
    GoRoute(
      path: '/journey-selection',
      name: 'journey-selection',
      builder: (context, state) => const JourneyPathSelectionScreen(),
    ),
    GoRoute(
      path: '/mentor-acceptance',
      name: 'mentor-acceptance',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return MentorAcceptanceScreen(
          mentorId: extra['mentorId'] as String?,
          mentorName: extra['mentorName'] as String?,
          elijahFamilyId: extra['elijahFamilyId'] as String?,
          elijahFamilyName: extra['elijahFamilyName'] as String?,
        );
      },
    ),
    GoRoute(
      path: '/mentor-unavailable',
      name: 'mentor-unavailable',
      builder: (context, state) => const MentorUnavailableScreen(),
    ),
    GoRoute(
      path: '/mentor-graduation',
      name: 'mentor-graduation',
      builder: (context, state) => const MentorGraduationScreen(),
    ),
    GoRoute(
      path: '/profile',
      name: 'profile',
      builder: (context, state) =>
          const DoubleBackToExitWrapper(child: ProfileScreen()),
    ),
    GoRoute(
      path: '/mentor-profile',
      name: 'mentor-profile',
      builder: (context, state) =>
          const DoubleBackToExitWrapper(child: MentorDashboardProfileScreen()),
    ),
    GoRoute(
      path: '/mentor-details/:id',
      name: 'mentor-details',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return MentorProfileScreen(mentorId: id);
      },
    ),
    GoRoute(
      path: '/disciple-details/:id',
      name: 'disciple-details',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return DiscipleProfileScreen(discipleId: id);
      },
    ),
    GoRoute(
      path: '/mentor-disciple-timeline/:id',
      name: 'mentor-disciple-timeline',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return MentorDiscipleTimelineScreen(discipleId: id);
      },
    ),
    GoRoute(
      path: '/mentor-disciple-level/:id/:week',
      name: 'mentor-disciple-level',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        final week = int.parse(state.pathParameters['week']!);
        return MentorDiscipleLevelScreen(discipleId: id, week: week);
      },
    ),
    GoRoute(
      path: '/edit-profile',
      name: 'edit-profile',
      builder: (context, state) => const EditProfileScreen(),
    ),
    GoRoute(
      path: '/reminder-settings',
      name: 'reminder-settings',
      builder: (context, state) => const ReminderSettingsScreen(),
    ),
    GoRoute(
      path: '/change-role',
      name: 'change-role',
      builder: (context, state) => const ChangeRoleScreen(),
    ),
    GoRoute(
      path: '/elijah-families',
      name: 'elijah-families',
      builder: (context, state) => const ElijahFamiliesScreen(),
    ),
    GoRoute(
      path: '/elijah-family-details/:id',
      name: 'elijah-family-details',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return ElijahFamilyDetailsScreen(familyId: id);
      },
    ),
    GoRoute(
      path: '/mentor-community',
      name: 'mentor-community',
      builder: (context, state) => const DoubleBackToExitWrapper(
          child: MentorCommunityManagementScreen()),
    ),
    GoRoute(
      path: '/mentor-community/family/:id',
      name: 'mentor-community-family-details',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return ElijahFamilyDetailsScreen(familyId: id);
      },
    ),
    GoRoute(
      path: '/elisha-people',
      name: 'elisha-people',
      builder: (context, state) => const ElishaPeopleScreen(),
    ),
    GoRoute(
      path: '/family-chat/:id',
      name: 'family-chat',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        final extra = state.extra as Map<String, dynamic>?;
        final familyName = extra?['familyName'] as String?;
        return FamilyChatScreen(familyId: id, familyName: familyName);
      },
    ),
    GoRoute(
      path: '/update-mentor-profile',
      name: 'update-mentor-profile',
      builder: (context, state) => const UpdateMentorProfileScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      name: 'dashboard',
      builder: (context, state) =>
          const DoubleBackToExitWrapper(child: DashboardScreen()),
    ),
    GoRoute(
      path: '/season',
      name: 'season',
      builder: (context, state) =>
          const DoubleBackToExitWrapper(child: SeasonScreen()),
    ),
    GoRoute(
      path: '/community',
      name: 'community',
      builder: (context, state) =>
          const DoubleBackToExitWrapper(child: CommunityScreen()),
    ),
    GoRoute(
      path: '/mentor-home',
      name: 'mentor-home',
      builder: (context, state) =>
          const DoubleBackToExitWrapper(child: MentorHomeScreen()),
    ),
    GoRoute(
      path: '/mentor-teach',
      name: 'mentor-teach',
      builder: (context, state) =>
          const DoubleBackToExitWrapper(child: MentorTeachScreen()),
    ),
    ShellRoute(
      builder: (context, state, child) {
        // state.uri is the full current URI e.g. /mentor-teach-lesson/ABC123/season
        // pathSegments[1] is always the familyId for all routes in this shell.
        final segments = state.uri.pathSegments;
        final familyId = segments.length > 1 ? segments[1] : '';
        final query = state.uri.queryParameters;
        final requestId = query['specialSessionId'];
        final discipleId = query['discipleId'];
        final specialWeek = int.tryParse(query['week'] ?? '');
        final specialDay = int.tryParse(query['day'] ?? '');
        final specialLessonId = query['lessonId'];
        final specialLesson = requestId != null &&
                discipleId != null &&
                specialWeek != null &&
                specialDay != null &&
                specialLessonId != null
            ? FamilyActiveLessonModel(
                familyId: familyId,
                mentorId: '',
                lastStartedBy: '',
                lessonId: specialLessonId,
                week: specialWeek,
                day: specialDay,
                startedAt: DateTime.now(),
                updatedAt: DateTime.now(),
              )
            : null;
        return ProviderScope(
          overrides: [
            teachingContextFamilyIdProvider.overrideWithValue(familyId),
            teachingSpecialSessionRequestIdProvider
                .overrideWithValue(specialLesson == null ? null : requestId),
            teachingSpecialDiscipleIdProvider
                .overrideWithValue(specialLesson == null ? null : discipleId),
            teachingSpecialLessonProvider.overrideWithValue(specialLesson),
            activeLessonSessionProvider.overrideWith(
                (ref) => ref.watch(teachingActiveLessonSessionProvider)),
            currentLessonProvider.overrideWith((ref) {
              final lessonsAsync = ref.watch(lessonsProvider);
              final session = ref.watch(activeLessonSessionProvider);

              if (lessonsAsync.isLoading) return const AsyncLoading();
              if (lessonsAsync.hasError) {
                return AsyncError(
                    lessonsAsync.error!, lessonsAsync.stackTrace!);
              }

              final lessons = lessonsAsync.value ?? [];
              final progress = session.userProgress;

              if (progress == null) {
                if (lessons.isNotEmpty) return AsyncData(lessons.first);
                return const AsyncData(null);
              }

              final currentWeek = progress.currentWeek;
              final currentDay = progress.currentDay;
              debugPrint(
                  'currentLessonProvider (TEACHING SCOPE): week=$currentWeek, day=$currentDay, lessonId=${progress.currentLessonId}');

              try {
                final lesson = lessons.firstWhere(
                    (l) => l.week == currentWeek && l.day == currentDay);
                debugPrint(
                    'currentLessonProvider (TEACHING SCOPE): FOUND ${lesson.lessonId}');
                return AsyncData(lesson);
              } catch (_) {
                debugPrint(
                    'currentLessonProvider (TEACHING SCOPE): NO LESSON for week=$currentWeek day=$currentDay');
                return const AsyncData(null);
              }
            }),
          ],
          child: child,
        );
      },
      routes: [
        GoRoute(
          path: '/mentor-teach-lesson/:familyId/season',
          name: 'mentor-teach-lesson-season',
          builder: (context, state) =>
              const DoubleBackToExitWrapper(child: SeasonScreen()),
        ),
        GoRoute(
          path: '/mentor-teach-lesson/:familyId/journey-progress',
          name: 'mentor-teach-lesson-journey-progress',
          builder: (context, state) {
            final weekStr = state.uri.queryParameters['week'];
            final week = weekStr != null ? int.tryParse(weekStr) : null;
            return LevelScreen(week: week);
          },
        ),
        GoRoute(
          path: '/mentor-teach-lesson/:familyId/today',
          name: 'mentor-teach-lesson-today',
          builder: (context, state) {
            final reviewMode =
                state.uri.queryParameters['reviewMode'] == 'true';
            final lessonId = state.uri.queryParameters['lessonId'];
            final weekStr = state.uri.queryParameters['week'];
            final dayStr = state.uri.queryParameters['day'];
            return buildLessonRoute(
                context,
                state,
                TodayScreen(
                  isReview: reviewMode,
                  lessonId: lessonId,
                  week: weekStr != null ? int.tryParse(weekStr) : null,
                  day: dayStr != null ? int.tryParse(dayStr) : null,
                ));
          },
        ),
        GoRoute(
          path: '/mentor-teach-lesson/:familyId/pre-checkin',
          name: 'mentor-teach-lesson-pre-checkin',
          builder: (context, state) =>
              buildLessonRoute(context, state, const PreCheckInScreen()),
        ),
        GoRoute(
          path: '/mentor-teach-lesson/:familyId/check-in',
          name: 'mentor-teach-lesson-check-in',
          builder: (context, state) =>
              buildLessonRoute(context, state, const CheckInScreen()),
        ),
        GoRoute(
          path: '/mentor-teach-lesson/:familyId/connect',
          name: 'mentor-teach-lesson-connect',
          builder: (context, state) =>
              buildLessonRoute(context, state, const ConnectScreen()),
        ),
        GoRoute(
          path: '/mentor-teach-lesson/:familyId/discover',
          name: 'mentor-teach-lesson-discover',
          builder: (context, state) =>
              buildLessonRoute(context, state, const DiscoverScreen()),
        ),
        GoRoute(
          path: '/mentor-teach-lesson/:familyId/challenge',
          name: 'mentor-teach-lesson-challenge',
          builder: (context, state) =>
              buildLessonRoute(context, state, const ChallengeScreen()),
        ),
        GoRoute(
          path: '/mentor-teach-lesson/:familyId/still-thirsty',
          name: 'mentor-teach-lesson-still-thirsty',
          builder: (context, state) =>
              buildLessonRoute(context, state, const StillThirstyScreen()),
        ),
        GoRoute(
          path: '/mentor-teach-lesson/:familyId/scripture-reader',
          name: 'mentor-teach-lesson-scripture-reader',
          builder: (context, state) {
            final lesson = state.extra;
            return buildLessonRoute(
              context,
              state,
              ScriptureReaderScreen(
                lesson: lesson is LessonModel ? lesson : null,
              ),
            );
          },
        ),
        GoRoute(
          path: '/mentor-teach-lesson/:familyId/daily-completion',
          name: 'mentor-teach-lesson-daily-completion',
          builder: (context, state) => DailyCompletionScreen(
            week: int.tryParse(state.uri.queryParameters['week'] ?? ''),
            day: int.tryParse(state.uri.queryParameters['day'] ?? ''),
          ),
        ),
        GoRoute(
          path: '/mentor-teach-lesson/:familyId/review-journey',
          name: 'mentor-teach-lesson-review-journey',
          builder: (context, state) => ReviewTodayJourneyScreen(
            week: int.tryParse(state.uri.queryParameters['week'] ?? ''),
            day: int.tryParse(state.uri.queryParameters['day'] ?? ''),
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/mentor-invites',
      name: 'mentor-invites',
      builder: (context, state) => const MentorInvitesScreen(),
    ),
    GoRoute(
      path: '/today',
      name: 'today',
      builder: (context, state) {
        final reviewMode = state.uri.queryParameters['reviewMode'] == 'true';
        final lessonId = state.uri.queryParameters['lessonId'];
        final weekStr = state.uri.queryParameters['week'];
        final dayStr = state.uri.queryParameters['day'];
        return buildLessonRoute(
            context,
            state,
            TodayScreen(
              isReview: reviewMode,
              lessonId: lessonId,
              week: weekStr != null ? int.tryParse(weekStr) : null,
              day: dayStr != null ? int.tryParse(dayStr) : null,
            ));
      },
    ),
    GoRoute(
      path: '/pre-checkin',
      name: 'pre-checkin',
      builder: (context, state) =>
          buildLessonRoute(context, state, const PreCheckInScreen()),
    ),
    GoRoute(
      path: '/check-in',
      name: 'check-in',
      builder: (context, state) =>
          buildLessonRoute(context, state, const CheckInScreen()),
    ),
    GoRoute(
      path: '/connect',
      name: 'connect',
      builder: (context, state) =>
          buildLessonRoute(context, state, const ConnectScreen()),
    ),
    GoRoute(
      path: '/discover',
      name: 'discover',
      builder: (context, state) =>
          buildLessonRoute(context, state, const DiscoverScreen()),
    ),
    GoRoute(
      path: '/challenge',
      name: 'challenge',
      builder: (context, state) =>
          buildLessonRoute(context, state, const ChallengeScreen()),
    ),
    GoRoute(
      path: '/still-thirsty',
      name: 'still-thirsty',
      builder: (context, state) =>
          buildLessonRoute(context, state, const StillThirstyScreen()),
    ),
    GoRoute(
      path: '/scripture-reader',
      name: 'scripture-reader',
      builder: (context, state) {
        final lesson = state.extra;
        return buildLessonRoute(
          context,
          state,
          ScriptureReaderScreen(
            lesson: lesson is LessonModel ? lesson : null,
          ),
        );
      },
    ),
    GoRoute(
      path: '/journey-progress',
      name: 'journey-progress',
      builder: (context, state) {
        final weekStr = state.uri.queryParameters['week'];
        final week = weekStr != null ? int.tryParse(weekStr) : null;
        return LevelScreen(week: week);
      },
    ),
    GoRoute(
      path: '/daily-completion',
      name: 'daily-completion',
      builder: (context, state) => DailyCompletionScreen(
        week: int.tryParse(state.uri.queryParameters['week'] ?? ''),
        day: int.tryParse(state.uri.queryParameters['day'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/notifications',
      name: 'notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/review-journey',
      name: 'review-journey',
      builder: (context, state) => ReviewTodayJourneyScreen(
        week: int.tryParse(state.uri.queryParameters['week'] ?? ''),
        day: int.tryParse(state.uri.queryParameters['day'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/wm-dashboard',
      name: 'wm-dashboard',
      builder: (context, state) =>
          const DoubleBackToExitWrapper(child: WithoutMentorDashboardScreen()),
    ),
    GoRoute(
      path: '/wm-season',
      name: 'wm-season',
      builder: (context, state) =>
          const DoubleBackToExitWrapper(child: WithoutMentorSeasonScreen()),
    ),
    GoRoute(
      path: '/wm-today',
      name: 'wm-today',
      builder: (context, state) {
        final reviewMode = state.uri.queryParameters['reviewMode'] == 'true';
        final lessonId = state.uri.queryParameters['lessonId'];
        final weekStr = state.uri.queryParameters['week'];
        final dayStr = state.uri.queryParameters['day'];
        return buildLessonRoute(
            context,
            state,
            WithoutMentorTodayScreen(
              isReview: reviewMode,
              lessonId: lessonId,
              week: weekStr != null ? int.tryParse(weekStr) : null,
              day: dayStr != null ? int.tryParse(dayStr) : null,
            ));
      },
    ),
    GoRoute(
      path: '/wm-check-in',
      name: 'wm-check-in',
      builder: (context, state) =>
          buildLessonRoute(context, state, const WithoutMentorCheckInScreen()),
    ),
    GoRoute(
      path: '/wm-connect',
      name: 'wm-connect',
      builder: (context, state) =>
          buildLessonRoute(context, state, const WithoutMentorConnectScreen()),
    ),
    GoRoute(
      path: '/wm-discover',
      name: 'wm-discover',
      builder: (context, state) =>
          buildLessonRoute(context, state, const WithoutMentorDiscoverScreen()),
    ),
    GoRoute(
      path: '/wm-challenge',
      name: 'wm-challenge',
      builder: (context, state) => buildLessonRoute(
          context, state, const WithoutMentorChallengeScreen()),
    ),
    GoRoute(
      path: '/wm-still-thirsty',
      name: 'wm-still-thirsty',
      builder: (context, state) => buildLessonRoute(
          context, state, const WithoutMentorStillThirstyScreen()),
    ),
    GoRoute(
      path: '/wm-daily-completion',
      name: 'wm-daily-completion',
      builder: (context, state) => WithoutMentorDailyCompletionScreen(
        week: int.tryParse(state.uri.queryParameters['week'] ?? ''),
        day: int.tryParse(state.uri.queryParameters['day'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/wm-review-today-journey',
      name: 'wm-review-today-journey',
      builder: (context, state) => WithoutMentorReviewTodayJourneyScreen(
        week: int.tryParse(state.uri.queryParameters['week'] ?? ''),
        day: int.tryParse(state.uri.queryParameters['day'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/wm-journey-progress',
      name: 'wm-journey-progress',
      builder: (context, state) {
        final weekStr = state.uri.queryParameters['week'];
        final week = weekStr != null ? int.tryParse(weekStr) : null;
        return WmJourneyProgressScreen(week: week);
      },
    ),
    GoRoute(
      path: '/need-mentor',
      name: 'need-mentor',
      builder: (context, state) => const NeedMentorScreen(),
    ),
    GoRoute(
      path: '/find-mentor',
      name: 'find-mentor',
      builder: (context, state) {
        final isChanging = state.uri.queryParameters['changing'] == 'true';
        return FindMentorScreen(isChangingMentor: isChanging);
      },
    ),
    GoRoute(
      path: '/pending-mentor-request',
      name: 'pending-mentor-request',
      builder: (context, state) => const PendingMentorRequestScreen(),
    ),
    GoRoute(
      path: '/app-information',
      name: 'app-information',
      builder: (context, state) => const AppInformationScreen(),
    ),
    GoRoute(
      path: '/help-support',
      name: 'help-support',
      builder: (context, state) => const HelpSupportScreen(),
    ),
    GoRoute(
      path: '/faq',
      name: 'faq',
      builder: (context, state) => const FaqScreen(),
    ),
    GoRoute(
      path: '/notes',
      name: 'notes',
      builder: (context, state) => const NotesScreen(),
    ),
    GoRoute(
      path: '/notes/week/:week',
      name: 'notes-week',
      builder: (context, state) => NotesScreen(
        week: int.parse(state.pathParameters['week']!),
      ),
    ),
    GoRoute(
      path: '/notes/week/:week/day/:day',
      name: 'notes-day',
      builder: (context, state) => NotesScreen(
        week: int.parse(state.pathParameters['week']!),
        day: int.parse(state.pathParameters['day']!),
      ),
    ),
    GoRoute(
      path: '/feedback',
      name: 'feedback',
      builder: (context, state) => const FeedbackScreen(),
    ),
  ],
);
