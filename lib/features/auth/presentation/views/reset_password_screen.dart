import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/widgets/app_header.dart';
import 'package:indiscipleship/features/onboarding/presentation/widgets/onboarding_button.dart';
import 'package:indiscipleship/providers/auth_provider.dart';
import 'package:indiscipleship/providers/auth_tab_provider.dart';
import 'package:indiscipleship/core/localization/l10n_extension.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  final String username;
  final String resetToken;

  const ResetPasswordScreen({
    super.key,
    required this.username,
      required this.resetToken,

  });

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

Future<void> _submit() async {
  final newPassword = _newPasswordController.text;
  final confirmPassword = _confirmPasswordController.text;

  if (newPassword.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.passwordCannotBeEmpty)),
    );
    return;
  }

  if (newPassword != confirmPassword) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.passwordsDoNotMatch)),
    );
    return;
  }

  if (_isSubmitting) return;

  setState(() => _isSubmitting = true);

  try {
    final authService = ref.read(authServiceProvider);

    // Stage 1: Reset the password.
    try {
   await authService.resetPassword(
          username: widget.username,
          newPassword: newPassword,
          resetToken: widget.resetToken,
        );

    } on FirebaseFunctionsException catch (e) {
     

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Password reset failed (${e.code}): '
              '${e.message ?? "Unknown error"}',
            ),
          ),
        );
      }
      return;
    }

    if (!mounted) return;

    // Stage 2: Sign in using the new password.
    final success = await authService.signIn(
      username: widget.username.trim().toLowerCase(),
      password: newPassword,
    );

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password reset succeeded, but automatic sign-in failed. '
            'Please sign in with your new password.',
          ),
        ),
      );
      ref.read(authTabProvider.notifier).setState('signIn');
      context.go('/login');
      return;
    }

    debugPrint('PASSWORD RESET FLOW: SIGN-IN SUCCESS');

    // Stage 3: Continue to the app.
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(
      'current_username',
      widget.username.trim().toLowerCase(),
    );

    if (!mounted) return;

    final isGranted = await Permission.notification.isGranted;
    final isPrompted =
        prefs.getBool('notificationsPrompted') ?? false;

    if (!mounted) return;

    if (isGranted || isPrompted) {
      context.go('/journey-selection');
    } else {
      context.go(
        '/notification-permission?nextRoute=/journey-selection',
      );
    }
  } catch (e, stackTrace) {
    debugPrint('POST-RESET FLOW ERROR: $e');
    debugPrintStack(stackTrace: stackTrace);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Operation failed: $e')),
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
    final allFilled = _newPasswordController.text.isNotEmpty &&
        _confirmPasswordController.text.isNotEmpty;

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
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          context.l10n.resetPassword,
                          style: GoogleFonts.manrope(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.l10n.resetPasswordDesc,
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),

                        // New Password Field
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.newPassword,
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _newPasswordController,
                              obscureText: !_isNewPasswordVisible,
                              onChanged: (_) => setState(() {}),
                              style: GoogleFonts.manrope(
                                color: theme.colorScheme.onSurface,
                                
                              ),
                              decoration: InputDecoration(
                                hintText: context.l10n.newPassword,
                                hintStyle: GoogleFonts.manrope(
                                  color: theme.colorScheme.onSurfaceVariant
                                      .withAlpha(128),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _isNewPasswordVisible
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _isNewPasswordVisible =
                                          !_isNewPasswordVisible;
                                    });
                                  },
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: theme.colorScheme.outlineVariant,
                                    width: 1.5,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: theme.colorScheme.outlineVariant,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                               validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a new password';
                                }

                                if (value.length < 4) {
                                  return 'Password must be at least 4 characters';
                                }

                                return null;
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Confirm Password Field
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.confirmPassword,
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _confirmPasswordController,
                              obscureText: !_isConfirmPasswordVisible,
                              onChanged: (_) => setState(() {}),
                              style: GoogleFonts.manrope(
                                color: theme.colorScheme.onSurface,
                              ),
                              decoration: InputDecoration(
                                hintText: context.l10n.confirmPassword,
                                hintStyle: GoogleFonts.manrope(
                                  color: theme.colorScheme.onSurfaceVariant
                                      .withAlpha(128),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _isConfirmPasswordVisible
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _isConfirmPasswordVisible =
                                          !_isConfirmPasswordVisible;
                                    });
                                  },
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: theme.colorScheme.outlineVariant,
                                    width: 1.5,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: theme.colorScheme.outlineVariant,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        _isSubmitting
                            ? const Center(child: CircularProgressIndicator())
                            : OnboardingButton(
                                text: context.l10n.updatePassword,
                                fontSize: 15,
                                onPressed: allFilled ? _submit : null,
                              ),
                      ],
                    ),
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
