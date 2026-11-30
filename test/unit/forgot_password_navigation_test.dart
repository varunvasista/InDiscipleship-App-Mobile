import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/features/auth/presentation/views/forgot_password_screen.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/providers/auth_tab_provider.dart';

void main() {
  testWidgets('system back from forgot password returns to sign-in tab',
      (tester) async {
    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, _) => Consumer(
            builder: (context, ref, _) => Scaffold(
              body: Column(
                children: [
                  Text(ref.watch(authTabProvider)),
                  TextButton(
                    onPressed: () {
                      ref.read(authTabProvider.notifier).setState('signIn');
                      context.push('/forgot-password');
                    },
                    child: const Text('Forgot Password'),
                  ),
                ],
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/forgot-password',
          builder: (_, __) => const ForgotPasswordScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot Password'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'testuser');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('signIn'), findsOneWidget);
    expect(find.text('Forgot Password'), findsOneWidget);
  });

  testWidgets('direct forgot-password entry falls back to sign-in',
      (tester) async {
    final router = GoRouter(
      initialLocation: '/forgot-password',
      routes: [
        GoRoute(
          path: '/forgot-password',
          builder: (_, __) => const ForgotPasswordScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (_, __) => Consumer(
            builder: (context, ref, _) => Scaffold(
              body: Text(ref.watch(authTabProvider)),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('signIn'), findsOneWidget);
  });
}
