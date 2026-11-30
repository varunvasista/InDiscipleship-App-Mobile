import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../l10n/app_localizations.dart';
import 'package:indiscipleship/features/notifications/data/notification_repository_impl.dart';

class LogoutButton extends ConsumerWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24.0),
      child: ElevatedButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (BuildContext dialogContext) {
              return AlertDialog(
                title: Text(localization.profileLogoutConfirmTitle),
                content: Text(localization.profileLogoutConfirmDesc),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    child: Text(localization.profileLogoutCancel),
                  ),
                  TextButton(
                    onPressed: () async {
                      final router = GoRouter.of(dialogContext);
                      final prefs = await SharedPreferences.getInstance();

                      // Unregister device token BEFORE clearing user session state
                      await ref
                          .read(notificationRepositoryProvider)
                          .unregisterDeviceToken();

                      await prefs.remove('last_visited_route');
                      await prefs.remove('current_username');
                      await prefs.remove('is_logged_in');
                      await prefs.remove('remember_me');
                      await prefs.remove('journey_status');
                      await prefs.remove('journey_type');
                      await prefs.remove('role');
                      await FirebaseAuth.instance.signOut();

                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                      }
                      router.go('/login');
                    },
                    child: Text(localization.profileLogout),
                  ),
                ],
              );
            },
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.surface,
          foregroundColor: theme.colorScheme.error,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: theme.colorScheme.error.withValues(alpha: 0.2),
            ),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout, size: 20),
            const SizedBox(width: 8),
            Text(
              localization.profileLogout,
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
