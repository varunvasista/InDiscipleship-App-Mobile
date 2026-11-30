import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/widgets/app_header.dart';
import 'package:indiscipleship/features/onboarding/presentation/widgets/onboarding_button.dart';
import 'package:indiscipleship/providers/auth_provider.dart';
import 'package:indiscipleship/providers/auth_tab_provider.dart';
import 'package:indiscipleship/core/localization/l10n_extension.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _usernameController = TextEditingController();
  bool _isChecking = false;
  bool _userNotFound = false;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  void _returnToSignIn() {
    ref.read(authTabProvider.notifier).setState('signIn');
    context.go('/login');
  }

  Future<void> _submit() async {
    final username = _usernameController.text.trim().toLowerCase();

    if (username.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your username.')),
      );
      return;
    }

    if (_isChecking) return;

    setState(() {
      _isChecking = true;
      _userNotFound = false;
    });

    try {
      final authService = ref.read(authServiceProvider);

      final accountExists =
          await authService.accountExistsForRecovery(username);

      if (!mounted) return;

      if (!accountExists) {
        setState(() => _userNotFound = true);
        return;
      }

      context.push(
        '/forgot-password/verify?username=${Uri.encodeComponent(username)}',
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to check your account: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isChecking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canReturnToPreviousRoute = GoRouter.of(context).canPop();

    return PopScope(
      canPop: canReturnToPreviousRoute,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _returnToSignIn();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const AppHeader(),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24.0),
                      child: _buildInputState(theme),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputState(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.forgotPasswordTitle,
          style: GoogleFonts.manrope(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.forgotPasswordDesc,
          style: GoogleFonts.manrope(
            fontSize: 14,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.username,
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                hintText: context.l10n.enterUsername,
                hintStyle: GoogleFonts.manrope(
                  color: theme.colorScheme.onSurfaceVariant.withAlpha(128),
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
        if (_userNotFound) ...[
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer.withAlpha(40),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.error.withAlpha(80),
              ),
            ),
            child: Column(
              children: [
                Text(
                  context.l10n.accountNotFound,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.accountNotFoundDesc,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      ref.read(authTabProvider.notifier).setState('signUp');
                      context.go('/login');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      context.l10n.createAccountBtn,
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 32),
        _isChecking
            ? const Center(child: CircularProgressIndicator())
            : OnboardingButton(
                text: context.l10n.continueBtn,
                fontSize: 15,
                onPressed: _submit,
              ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: _returnToSignIn,
          child: Text(
            context.l10n.backToSignIn,
            style: GoogleFonts.manrope(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
