import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/features/profile/presentation/widgets/deactivate_account_tile.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('cancelling username confirmation closes without an exception',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'current_username': 'testuser',
    });
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: DeactivateAccountTile(),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Delete Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('valid username opens final warning and can be cancelled',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'current_username': 'testuser',
    });
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: DeactivateAccountTile(),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Delete Account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'testuser');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Are you sure?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
