import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/providers/auth_provider.dart';
import 'package:indiscipleship/providers/auth_tab_provider.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';

class DeactivateAccountTile extends ConsumerWidget {
  const DeactivateAccountTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: () => _startDeactivation(context, ref),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            Icon(Icons.person_off_outlined,
                size: 20, color: theme.colorScheme.error),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Delete Account',
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.error,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startDeactivation(BuildContext context, WidgetRef ref) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final expectedUsername =
        prefs.getString('current_username')?.trim().toLowerCase();
    if (expectedUsername == null || expectedUsername.isEmpty) {
      _showMessage(
          context, 'Could not identify your account. Please sign in again.');
      return;
    }

    final confirmedUsername = await showDialog<String>(
      context: context,
      builder: (_) => _UsernameConfirmationDialog(
        expectedUsername: expectedUsername,
      ),
    );

    if (confirmedUsername == null || !context.mounted) return;

    final shouldDeactivate = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Are you sure?'),
        content: const Text(
          'Your account will be deleted and you will be signed out. '
          'This action cannot be undone. Are you sure you want to continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete Account'),
          ),
        ],
      ),
    );

    if (shouldDeactivate != true || !context.mounted) return;

    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Expanded(child: Text('Deleting account...')),
            ],
          ),
        ),
      ),
    );

    try {
      await ref.read(authServiceProvider).deactivateAccount(confirmedUsername);
    } on Object catch (error) {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        _showMessage(context, 'Unable to delete account: $error');
      }
      return;
    }

    if (!context.mounted) return;
    await prefs.remove('last_visited_route');
    await prefs.remove('current_username');
    await prefs.remove('is_logged_in');
    await prefs.remove('remember_me');
    await prefs.remove('journey_status');
    await prefs.remove('journey_type');
    await prefs.remove('role');

    Object? signOutError;
    try {
      await FirebaseAuth.instance.signOut();
    } on Object catch (error) {
      signOutError = error;
    }

    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    ref.read(authTabProvider.notifier).setState('signUp');
    router.go('/login');
    if (signOutError != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Your account was deactivated, but sign-out failed: $signOutError',
          ),
        ),
      );
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _UsernameConfirmationDialog extends StatefulWidget {
  const _UsernameConfirmationDialog({required this.expectedUsername});

  final String expectedUsername;

  @override
  State<_UsernameConfirmationDialog> createState() =>
      _UsernameConfirmationDialogState();
}

class _UsernameConfirmationDialogState
    extends State<_UsernameConfirmationDialog> {
  final _usernameController = TextEditingController();
  bool _usernameMismatch = false;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  void _submit() {
    final enteredUsername = _usernameController.text.trim().toLowerCase();
    if (enteredUsername != widget.expectedUsername) {
      setState(() => _usernameMismatch = true);
      return;
    }
    Navigator.of(context).pop(enteredUsername);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete Account'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Enter your username to continue.'),
          const SizedBox(height: 16),
          TextField(
            controller: _usernameController,
            autofocus: true,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: 'Username',
              errorText: _usernameMismatch
                  ? 'That username does not match your account.'
                  : null,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) {
              if (_usernameMismatch) {
                setState(() => _usernameMismatch = false);
              }
            },
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Continue'),
        ),
      ],
    );
  }
}
