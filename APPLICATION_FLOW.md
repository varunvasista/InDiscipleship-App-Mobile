# InDiscipleship Application Flow

This document describes the user-facing flow implemented in the Flutter application, from first launch through discipleship completion. It is based on the current route and screen implementations; it is not a product specification.

## 1. Application overview

InDiscipleship is a localized Flutter application for a guided discipleship journey. A user can follow the journey independently or with a mentor. Mentors can manage disciples and Elijah Families, and disciples assigned to a family can use its Community chat.

The app uses:

- Flutter with Riverpod for application state and dependency access.
- GoRouter for navigation.
- Firebase Authentication and Cloud Firestore for user, lesson, progress, family, and chat data.
- Firebase Cloud Functions for parts of account registration and authentication.
- Shared Preferences for local first-run and notification choices.
- Flutter localization, with ARB resources for supported languages.

The primary user roles are **disciple**, **mentor**, and **admin**. Disciple journey modes are **with mentor** and **without mentor**.

## 2. High-level flow

```mermaid
flowchart TD
    A[Launch app] --> B[Initialize Firebase, preferences, timezone, reminders]
    B --> C{First-run setup complete?}
    C -- No --> D[Choose language]
    D --> E[Onboarding]
    E --> F[Intro video]
    C -- Yes --> G{Signed in?}
    F --> H[Sign in or create account]
    G -- No --> H
    G -- Yes --> I[Load user profile]
    H --> J{Sign in or sign up}
    J -- Sign up --> K[Account details and security questions]
    K --> L[Create account and authenticate]
    J -- Sign in --> L
    L --> M[Notification prompt if needed]
    M --> I
    I --> N{Role / account state}
    N -- Mentor --> O[Mentor home]
    N -- Admin --> P[Admin area]
    N -- Disciple accepted by mentor, acceptance unseen --> Q[Mentor acceptance]
    N -- Disciple --> R{Journey configured?}
    R -- No --> S[Journey selection]
    S --> T{Choose path}
    T -- With mentor --> U[Find/request mentor]
    U --> V[Wait for acceptance or continue after connection]
    T -- Without mentor --> W[Without-mentor dashboard]
    R -- Yes --> X[Journey dashboard]
    V --> Y[With-mentor dashboard]
    W --> Z[Complete daily lesson stages]
    X --> Z
    Y --> Z
    Z --> AA[Daily completion and progress update]
    AA --> AB{Program complete?}
    AB -- No --> AC[Continue to season / next lesson]
    AC --> Z
    AB -- Yes --> AD[Completion / graduation experience]
```

## 3. First launch and returning launch

1. `main.dart` initializes Firebase, timezone support, Shared Preferences, and notification/reminder services before building the router-backed application.
2. The splash screen checks saved setup state and the Firebase session:
   - On a first launch, the user is taken through language selection, onboarding, and the intro video.
   - A returning signed-out user is directed to authentication.
   - A signed-in user is routed according to their profile role, journey state, and mentor-acceptance state.
3. A signed-in disciple with a newly accepted mentor may first be shown the mentor-acceptance screen. Mentors and admins are sent to their role-specific areas.
4. Notification permission is requested when it has not already been granted or prompted. The user can enable notifications or continue without them.

Relevant implementation:

- [Application entry point](lib/main.dart)
- [Splash routing](lib/features/splash/presentation/views/splash_screen.dart)
- [Route configuration](lib/core/navigation/app_router.dart)
- [Language selection](lib/features/language_selection/presentation/views/language_selection_screen.dart)
- [Onboarding](lib/features/onboarding/presentation/views/onboarding_screen.dart)
- [Notification permission](lib/features/notifications/presentation/views/notification_permission_screen.dart)

## 4. Authentication and account setup

### Sign up

1. The user opens the authentication screen and chooses the registration flow.
2. The user enters account information. Username handling trims whitespace and normalizes the submitted username to lowercase for account operations.
3. Registration continues to the security-question screen.
4. The account/security answers are submitted through the authentication and registration services. The app establishes the Firebase session and loads the new profile.
5. The user is prompted for notification permission if needed, then continues to journey selection.
6. An initial user-progress record is created when progress is first loaded; it starts at Week 1, Day 1.

### Sign in

1. The user enters credentials on the authentication screen.
2. The submitted username is trimmed and normalized before authentication.
3. On success, profile and progress providers are refreshed and the daily streak is updated.
4. The next route is selected from the account profile:
   - Mentor → mentor home.
   - Admin → admin area.
   - Disciple with a newly accepted mentor → mentor acceptance.
   - Other disciples → journey selection (which can resume or configure their journey).
5. Notification permission is shown first if the app determines it is needed.

The app also includes account recovery routes for users who cannot sign in. The detailed recovery steps depend on the recovery/security-question screens and are separate from the normal sign-in path.

Relevant implementation:

- [Authentication screen](lib/features/auth/presentation/views/auth_screen.dart)
- [Security questions and registration completion](lib/features/auth/presentation/views/security_questions_screen.dart)
- [Profile routing](lib/features/profile/providers/profile_providers.dart)
- [Authentication service](lib/features/auth/data/auth_service.dart)

## 5. Disciple journey selection

After authentication, journey selection determines whether the disciple proceeds independently or seeks a mentor.

### Without a mentor

1. The user chooses to continue alone.
2. The app persists the `without_mentor` journey type.
3. The user proceeds to the without-mentor dashboard and its equivalent journey/progress screens.
4. Daily lessons use the without-mentor lesson routes (`/wm-*`).

### With a mentor

1. The user chooses the mentor-supported path.
2. The user can browse available mentors, search, and filter by the criteria exposed on the Find Mentor screen.
3. A mentor request can remain pending. The pending-request screen offers **Find More Mentors** and **Maybe Later**.
4. A mentor can accept or reject an invitation. When the accepted connection is reflected in the disciple profile, the user proceeds through mentor acceptance if that acceptance has not yet been acknowledged.
5. The disciple then uses the with-mentor dashboard and lesson routes.

Relevant implementation:

- [Journey path selection](lib/features/journey_selection/presentation/views/journey_path_selection_screen.dart)
- [Need-mentor decision](lib/features/journey_selection/presentation/views/need_mentor_screen.dart)
- [Find Mentor](lib/features/mentor/presentation/views/find_mentor_screen.dart)
- [Pending mentor request](lib/features/mentor/presentation/views/pending_mentor_request_screen.dart)
- [Mentor invitation management](lib/features/mentor/presentation/views/mentor_invites_screen.dart)

## 6. Disciple home and primary navigation

The dashboard is the normal starting point for a returning disciple. It presents journey context, progress, and access to the rest of the app. The with-mentor and without-mentor dashboards use parallel journey-specific screens.

The bottom navigation currently provides the main destinations:

- **Today**: In the current implementation, a non-teaching disciple's tap opens the journey-progress screen (`/journey-progress` or `/wm-journey-progress`). During an active mentor teaching session it opens the teaching Today flow. This is the current routing behavior even though the destination is labelled Today.
- **Season**: Shows the multi-week journey and week status. Future weeks may be locked until earlier progress is complete. Lesson-row navigation is intentionally disabled on the Season screens at present.
- **Community**: Opens role- and membership-specific community content (see Section 9).
- **Profile**: Opens profile, journey-level, preferences, account, help/support, and logout options.

Relevant implementation:

- [Bottom navigation](lib/common/widgets/app_bottom_navigation.dart)
- [Dashboard header](lib/features/dashboard/presentation/widgets/dashboard_header.dart)
- [With-mentor Season screen](lib/features/dashboard/presentation/views/season_screen.dart)
- [With-mentor progress screen](lib/features/level/presentation/views/level_screen.dart)
- [Without-mentor progress screen](lib/features/disciple_without_mentor/presentation/views/wm_journey_progress_screen.dart)
- [Profile screen](lib/features/profile/presentation/views/profile_screen.dart)

## 7. Daily lesson flow

The program is organized as 12 weeks, with five lesson days per week. The active week/day and completion state are loaded from user progress. Lesson content can be loaded from the lesson/program data sources.

### With a mentor

The normal disciple lesson sequence includes:

1. Pre-check-in.
2. Check-in.
3. Connect.
4. Discover.
5. Challenge.
6. Still Thirsty / response completion.

The mentor-led flow is different in that it is scoped to an Elijah Family and a teaching session. It can include attendance and mentor-controlled progression; progress changes are applied to the family’s disciples through the mentor session flow.

### Without a mentor

The without-mentor lesson screens use their `/wm-*` route equivalents. The user works through the lesson stages without the mentor pre-check-in/attendance context.

### Completing a lesson

1. Lesson-stage completion and responses are saved through the progress/session controller and repository.
2. Lesson completion updates totals and the active week/day; a daily completion screen summarizes achievement, progress, streak, and reflection.
3. **Continue** returns to the relevant Season screen; for a mentor teaching session it returns to the family’s teaching Season.
4. **Review** opens the matching review flow (`/review-journey`, `/wm-review-today-journey`, or the mentor teaching review flow).
5. If completion marks the program as finished, the completion action can route to the mentor graduation screen.

Relevant implementation:

- [Today lesson screen](lib/features/today/presentation/views/today_screen.dart)
- [Lesson session and stage controller](lib/features/lesson_flow/shared/providers/active_lesson_session_provider.dart)
- [Progress controller](lib/features/user_progress/presentation/controllers/user_progress_controller.dart)
- [Progress repository](lib/features/user_progress/data/repositories/user_progress_repository.dart)
- [With-mentor daily completion](lib/features/daily_completion/presentation/views/daily_completion_screen.dart)
- [Without-mentor daily completion](lib/features/disciple_without_mentor/presentation/views/wm_daily_completion_screen.dart)
- [Completion actions](lib/features/daily_completion/presentation/widgets/completion_actions.dart)
- [Progress model](lib/features/user_progress/data/models/user_progress_model.dart)

## 8. Mentor and Elijah Family flow

Mentors enter through the mentor home rather than the disciple journey-selection flow. Mentor-facing areas include disciple/invitation management, family management, and mentor-led teaching.

1. A mentor reviews invitations in pending, accepted, and rejected lists.
2. When an invitation is accepted, the mentor can associate the disciple with an existing Elijah Family or create a family as part of assignment.
3. Family details allow the mentor to manage the family name/description and its membership. A family with current members cannot be deleted until its disciples are moved.
4. A mentor can launch a family-scoped teaching session. Its lesson routes carry the family ID and use mentor-controlled progress/attendance logic.
5. Mentor teaching progress can be reviewed from the mentor teaching review screen. Completing a teaching lesson returns to that family’s Season screen.

Relevant implementation:

- [Mentor home](lib/features/mentor/presentation/views/mentor_home_screen.dart)
- [Mentor invitations](lib/features/mentor/presentation/views/mentor_invites_screen.dart)
- [Mentor invitation card](lib/features/mentor/presentation/widgets/mentor_invite_card.dart)
- [Find Mentor and request flow](lib/features/mentor/presentation/views/find_mentor_screen.dart)
- [Elijah Family details and membership](lib/features/mentor/presentation/views/elijah_family_details_screen.dart)
- [Elijah Family providers](lib/features/mentor/providers/elijah_family_providers.dart)

## 9. Community and family chat

Community is the current bottom-navigation destination for social/family access:

- A mentor sees mentor community content.
- A disciple with an assigned Elijah Family is shown that family's chat, using the assigned family information.
- A disciple without an assigned family sees a simple not-a-member message instead of a family chat.
- The family chat can be opened from Community and identifies its family by family ID.
- Family chat uses Firestore messages/participants and provides the Community bottom-navigation context where enabled.

The previous dashboard-level community/chat shortcut is not part of the current dashboard header flow; Community is accessed from the bottom navigation.

Relevant implementation:

- [Community screen](lib/features/community/presentation/views/community_screen.dart)
- [Family chat screen](lib/features/community/presentation/views/family_chat_screen.dart)
- [Family chat repository](lib/features/community/data/repositories/family_chat_repository.dart)
- [Bottom navigation](lib/common/widgets/app_bottom_navigation.dart)

## 10. Progress, completion, and returning users

Progress is stored per user and includes the journey type, active week/day/lesson, completed lesson/week counts, completion percentage, streak, time spent, and program completion state. Lesson-stage responses can be saved as drafts and submitted.

When a disciple returns:

1. Splash/auth routing restores the signed-in profile.
2. The dashboard/progress streams load the active journey state.
3. The user resumes from the current lesson/day, or can inspect available progress and completed weeks.
4. Completing all program lessons changes the progress state to program-completed; the Season/progress screens show completion rather than an active week. The app may route to the graduation experience when completion is reported.

Relevant implementation:

- [User progress model](lib/features/user_progress/data/models/user_progress_model.dart)
- [User progress repository](lib/features/user_progress/data/repositories/user_progress_repository.dart)
- [With-mentor progress screen](lib/features/level/presentation/views/level_screen.dart)
- [Without-mentor progress screen](lib/features/disciple_without_mentor/presentation/views/wm_journey_progress_screen.dart)
- [Mentor graduation screen](lib/features/mentor/presentation/views/mentor_graduation_screen.dart)

## 11. Profile, preferences, and sign-out

The Profile screen groups profile and journey information, preferences, account options, help/support, and logout. Notification settings can be changed after onboarding as well as during the first permission prompt. Signing out returns the user to the signed-out entry flow; a later sign-in reloads the role and journey state.

Relevant implementation:

- [Profile screen](lib/features/profile/presentation/views/profile_screen.dart)
- [Profile providers](lib/features/profile/providers/profile_providers.dart)
- [Notification permission/settings screen](lib/features/notifications/presentation/views/notification_permission_screen.dart)

## 12. Main route reference

The route names below are the significant routes in the user journeys; the route configuration contains additional detail and nested mentor-teaching routes.

| Area | Representative routes |
|---|---|
| Startup and onboarding | `/splash`, language selection, `/onboarding`, `/intro-video` |
| Authentication | `/login`, `/security-questions`, account recovery routes |
| Journey setup | `/journey-selection`, mentor decision, `/find-mentor` |
| Mentor connection | `/pending-mentor-request`, `/mentor-acceptance` |
| Role landing pages | `/dashboard`, `/wm-dashboard`, `/mentor-home`, `/admin` |
| Disciple journey | `/today`, `/season`, `/journey-progress`, `/wm-today`, `/wm-season`, `/wm-journey-progress` |
| Lesson completion/review | `/daily-completion`, `/wm-daily-completion`, `/review-journey`, `/wm-review-today-journey` |
| Community and profile | `/community`, family chat, `/profile` |
| Completion | `/mentor-graduation` |

For the authoritative route definitions, see [app_router.dart](lib/core/navigation/app_router.dart).

## 13. Data areas used by the flow

The main Firestore data areas visible in the repositories include:

- `users` for account/profile and journey choices.
- `lessons` and `program` for lesson and program content.
- `user_progress`, with `completed_lessons` and `lesson_progress` subcollections, for lesson completion and progress.
- `elijah_families`, mentor invite/attendance data, and `family_active_lessons` for mentor/family operations.
- `family_chats`, with `messages` and `participants` subcollections, for family chat.
- `notifications` and per-user notification settings for notifications/reminders.

The repositories and security rules remain authoritative for exact schemas and access permissions.
