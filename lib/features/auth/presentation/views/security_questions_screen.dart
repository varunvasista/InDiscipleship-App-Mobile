import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/localization/l10n_extension.dart';
import 'package:indiscipleship/providers/security_questions_provider.dart';
import 'package:indiscipleship/features/onboarding/presentation/widgets/onboarding_button.dart';
import 'package:indiscipleship/core/widgets/app_header.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:indiscipleship/providers/sign_up_data_provider.dart';
import 'package:indiscipleship/providers/auth_provider.dart';
import 'package:indiscipleship/features/language_selection/presentation/controllers/language_selection_controller.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';

class SecurityQuestionsScreen extends ConsumerStatefulWidget {
  const SecurityQuestionsScreen({super.key});

  @override
  ConsumerState<SecurityQuestionsScreen> createState() =>
      _SecurityQuestionsScreenState();
}

class _SecurityQuestionsScreenState
    extends ConsumerState<SecurityQuestionsScreen> {
  final Map<int, TextEditingController> _controllers = {};
  bool _isSubmitting = false;

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() async {
    final questions = ref.read(securityQuestionsProvider).value ?? [];
    final allFilled = _controllers.values.length == questions.length &&
        _controllers.values.every((c) => c.text.trim().isNotEmpty);
    if (!allFilled) return;

    final signUpData = ref.read(signUpDataProvider);
    if (signUpData == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Missing signup data. Please try again.')),
        );
        context.go('/login');
      }
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final questions = ref.read(securityQuestionsProvider).value ?? [];
      final answers = <String, String>{};
      for (var q in questions) {
        if (_controllers.containsKey(q.id)) {
          answers[q.key] = _controllers[q.id]!.text;
        }
      }

      final authService = ref.read(authServiceProvider);
      await authService.signUp(
        fullName: signUpData.fullName,
        username: signUpData.username,
        password: signUpData.password,
        language: signUpData.language,
        ageGroup: signUpData.ageGroup,
        country: signUpData.country,
        acceptedTerms: signUpData.acceptedTerms,
        securityAnswers: answers,
      );

      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setString('selected_language', signUpData.language);

      await ref
          .read(languageSelectionProvider.notifier)
          .changeLanguage(signUpData.language);

      // Clear sign up data from memory
      ref.read(signUpDataProvider.notifier).set(null);

      // Authenticate the user by saving to SharedPreferences
      await prefs.setBool('is_logged_in', true);
      await prefs.setString('current_username', signUpData.username);

      // Invalidate profile providers so they reload with the new username
      ref.invalidate(profileProvider);
      ref.invalidate(userProfileStreamProvider);

      if (!mounted) return;
      final isGranted = await Permission.notification.isGranted;
      final isPrompted = prefs.getBool('notificationsPrompted') ?? false;

      if (!mounted) return;
      final router = GoRouter.of(context);
      if (isGranted || isPrompted) {
        router.go('/intro-video');
      } else {
        router.go('/notification-permission?nextRoute=/intro-video');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final questionsAsyncValue = ref.watch(securityQuestionsProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppHeader(),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: questionsAsyncValue.when(
                    data: (questions) {
                      if (questions.isEmpty) {
                        return Center(
                          child: Text(
                            'No security questions found.',
                            style: GoogleFonts.manrope(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        );
                      }

                      // Initialize controllers
                      if (_controllers.isEmpty) {
                        for (var q in questions) {
                          _controllers[q.id] = TextEditingController();
                        }
                      }

                      final allFilled =
                          _controllers.values.length == questions.length &&
                              _controllers.values
                                  .every((c) => c.text.trim().isNotEmpty);

                      return SingleChildScrollView(
                        padding: const EdgeInsets.only(
                          top: 32.0,
                          left: 24.0,
                          right: 24.0,
                          bottom: 24.0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              "Security Questions",
                              style: GoogleFonts.manrope(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Please answer these questions to help secure your account.",
                              style: GoogleFonts.manrope(
                                fontSize: 14,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 32),
                            ...questions.asMap().entries.map((entry) {
                              final q = entry.value;
                              final qText = context.l10n
                                  .securityQuestionForOrder(entry.key + 1);

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 20.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      qText,
                                      style: GoogleFonts.manrope(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: _controllers[q.id],
                                      onChanged: (_) => setState(() {}),
                                      style: GoogleFonts.manrope(
                                        color: theme.colorScheme.onSurface,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: "Your answer",
                                        hintStyle: GoogleFonts.manrope(
                                          color: theme
                                              .colorScheme.onSurfaceVariant
                                              .withAlpha(128),
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          borderSide: BorderSide(
                                            color: theme
                                                .colorScheme.outlineVariant,
                                            width: 1.5,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          borderSide: BorderSide(
                                            color: theme
                                                .colorScheme.outlineVariant,
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                            const SizedBox(height: 12),
                            _isSubmitting
                                ? const Center(
                                    child: CircularProgressIndicator())
                                : OnboardingButton(
                                    text: "Continue →",
                                    fontSize: 15,
                                    onPressed: allFilled ? _submit : null,
                                  ),
                          ],
                        ),
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text('Error: $err')),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
