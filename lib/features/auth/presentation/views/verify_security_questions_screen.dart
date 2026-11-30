import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/localization/l10n_extension.dart';
import 'package:indiscipleship/providers/security_questions_provider.dart';
import 'package:indiscipleship/features/onboarding/presentation/widgets/onboarding_button.dart';
import 'package:indiscipleship/core/widgets/app_header.dart';
import 'package:indiscipleship/providers/auth_provider.dart';

class VerifySecurityQuestionsScreen extends ConsumerStatefulWidget {
  final String username;

  const VerifySecurityQuestionsScreen({
    super.key,
    required this.username,
  });

  @override
  ConsumerState<VerifySecurityQuestionsScreen> createState() =>
      _VerifySecurityQuestionsScreenState();
}

class _VerifySecurityQuestionsScreenState
    extends ConsumerState<VerifySecurityQuestionsScreen> {
  final Map<int, TextEditingController> _controllers = {};
  bool _isSubmitting = false;

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    final questions = ref.read(securityQuestionsProvider).value ?? [];

    if (questions.length != 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load both security questions.'),
        ),
      );
      return;
    }

    final answers = <String, String>{};

    for (final question in questions) {
      final controller = _controllers[question.id];
      final answer = controller?.text.trim() ?? '';

      if (answer.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please answer every security question.'),
          ),
        );
        return;
      }

      answers[question.key] = answer.toLowerCase();
    }

    setState(() => _isSubmitting = true);

    final authService = ref.read(authServiceProvider);

    try {
      final resetToken = await authService.verifySecurityAnswers(
        widget.username.trim().toLowerCase(),
        answers,
      );

      if (!mounted) return;

      if (resetToken != null && resetToken.isNotEmpty) {
        context.push(
          '/forgot-password/reset'
          '?username=${Uri.encodeComponent(widget.username.trim().toLowerCase())}'
          '&token=${Uri.encodeComponent(resetToken)}',
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Security answers could not be verified.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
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
                              context.l10n.verifyIdentity,
                              style: GoogleFonts.manrope(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              context.l10n.verifyIdentityDesc,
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
                                        hintText: context.l10n.yourAnswer,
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
                                    text: context.l10n.verifyAnswersBtn,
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
