import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/localization/locale_provider.dart';
import 'package:indiscipleship/features/splash/presentation/controllers/splash_controller.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/profile/data/models/user_profile_model.dart';
import 'package:indiscipleship/core/services/notification_navigation_service.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Premium elegant Splash Screen.
/// Displays centered circular logo and "InDiscipleship" Title on a subtle gradient background.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final SplashController _controller;
  late final AnimationController _animController;

  // Staggered animations
  late final Animation<double> _logoFadeAnimation;
  late final Animation<double> _logoScaleAnimation;
  late final Animation<double> _titleFadeAnimation;

  @override
  void initState() {
    super.initState();

    // Animation timeline: runs for 3.5 seconds of the 5-second total duration
    _animController = AnimationController(
      duration: const Duration(milliseconds: 3500),
      vsync: this,
    );

    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.0, 0.40, curve: Curves.easeIn),
      ),
    );

    _logoScaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.0, 0.40, curve: Curves.easeOut),
      ),
    );

    _titleFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.40, 0.80, curve: Curves.easeIn),
      ),
    );

    // Initialize the splash controller with callback to navigate after 5s
    _controller = SplashController(
      onTimerFinished: () async {
        if (!mounted) return;
        final prefs = ref.read(sharedPreferencesProvider);
        final languageSelectionCompleted =
            prefs.getBool('language_selection_completed') ?? false;
        final onboardingCompleted =
            prefs.getBool('onboarding_completed') ?? false;
        final introVideoWatched = prefs.getBool('intro_video_watched') ?? false;

        if (prefs.getBool('remember_me') == false) {
          await FirebaseAuth.instance.signOut();
          await prefs.remove('current_username');
          await prefs.remove('is_logged_in');
          await prefs.remove('remember_me');
        }

        final hasFirebaseSession = FirebaseAuth.instance.currentUser != null;
        final isPrefsLoggedIn = prefs.getBool('is_logged_in') ?? false;

        final isLoggedIn = isPrefsLoggedIn && hasFirebaseSession;

        if (!languageSelectionCompleted) {
          // ignore: use_build_context_synchronously
          context.go('/language-selection');
        } else if (!onboardingCompleted) {
          // ignore: use_build_context_synchronously
          context.go('/onboarding');
        } else if (!introVideoWatched) {
          // ignore: use_build_context_synchronously
          context.go('/intro-video');
        } else if (!isLoggedIn) {
          // If we had a stale prefs session but no Firebase session, clear it to prevent bugs
          if (isPrefsLoggedIn) {
            await prefs.remove('current_username');
            await prefs.remove('is_logged_in');
          }
          if (!mounted) return;
          context.go('/login');
        } else {
          // Logged-in: route dynamically using profile providers.
          // Wait for profile to load to ensure target route is correct
          UserProfileModel? profile;
          try {
            profile = await ref.read(profileProvider.future);
          } catch (_) {}

          if (!mounted) return;

          String targetRoute = '/journey-selection';
          if (profile != null) {
            if (profile.role == 'mentor') {
              targetRoute = '/mentor-home';
            } else if (profile.role == 'admin') {
              targetRoute = '/admin';
            }
          }

          // Force to mentor-acceptance if disciple was just accepted by a mentor
          if (profile != null &&
              profile.role != 'mentor' &&
              profile.role != 'admin' &&
              profile.mentorConnected == true &&
              !profile.mentorAcceptanceSeen) {
            targetRoute = '/mentor-acceptance';
          }

          NotificationNavigationService.navigateFromSplash(
              context, targetRoute);
        }
      },
    );

    // Start timer and start animation
    _controller.startTimer();
    _animController.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.primary.withValues(alpha: isDark ? 0.08 : 0.10),
              theme.colorScheme.primary.withValues(alpha: 0.0),
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              double maxWidth;
              if (constraints.maxWidth < 600) {
                maxWidth = constraints.maxWidth;
              } else if (constraints.maxWidth < 1024) {
                maxWidth = 600;
              } else {
                maxWidth = 700;
              }

              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Spacer(),
                        // Animated Logo
                        AnimatedBuilder(
                          animation: _animController,
                          builder: (context, child) {
                            return Opacity(
                              opacity: _logoFadeAnimation.value,
                              child: Transform.scale(
                                scale: _logoScaleAnimation.value,
                                child: child,
                              ),
                            );
                          },
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                                maxWidth: 240, maxHeight: 120),
                            child: Image.asset(
                              'assets/images/splash_logo.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),

                        // Spacing gap (24px)
                        const SizedBox(height: 24),

                        // Animated Title "InDiscipleship"
                        AnimatedBuilder(
                          animation: _animController,
                          builder: (context, child) {
                            return Opacity(
                              opacity: _titleFadeAnimation.value,
                              child: child,
                            );
                          },
                        ),
                        Spacer(),
                          FutureBuilder<PackageInfo>(
                          future: PackageInfo.fromPlatform(),
                          builder: (context, snapshot) {
                            final version = snapshot.data?.version;
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                              child: Text(
                                version == null
                                    ? 'Version unavailable'
                                    : 'Version $version',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.manrope(
                                  fontSize: 12,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
