import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:indiscipleship/firebase_options.dart';
import 'package:indiscipleship/features/auth/data/auth_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Authentication Backend Tests', () {
    late AuthService authService;

    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      authService = AuthService();
    });

    testWidgets('Full Authentication Flow', (tester) async {
      final uniqueId = DateTime.now().millisecondsSinceEpoch;
      final username = 'testuser_$uniqueId';

      const password = 'TestPassword123!';
      const changedPassword = 'ChangedPassword456!';
      const resetPassword = 'ResetPassword789!';

      // Use the exact keys configured in
      // security_questions/default_questions.
      final securityAnswers = <String, String>{
        'security_q1': 'blue',
        'security_q2': 'fluffy',
        'security_q3': 'paris',
        'security_q4': 'summer',
      };

      debugPrint('Testing username: $username');

      // 1. Check username availability.
      final isAvailable = await authService.isUsernameAvailable(username);

      expect(
        isAvailable,
        isTrue,
        reason: 'The new username should be available.',
      );

      // 2. Register the user.
      await authService.signUp(
        fullName: 'Test User',
        username: username,
        password: password,
        language: 'en',
        ageGroup: 'adult',
        country: 'US',
        acceptedTerms: true,
        securityAnswers: securityAnswers,
      );

      expect(FirebaseAuth.instance.currentUser, isNotNull);
      final uid = FirebaseAuth.instance.currentUser!.uid;

      debugPrint('Signup successful. Firebase UID: $uid');

      // 3. Change password while authenticated.
      await authService.changePassword(
        currentPassword: password,
        newPassword: changedPassword,
      );

      debugPrint('Change password successful.');

      // 4. Sign out and verify the changed password works.
      await FirebaseAuth.instance.signOut();

      expect(FirebaseAuth.instance.currentUser, isNull);

      final changedPasswordLogin = await authService.signIn(
        username: username,
        password: changedPassword,
      );

      expect(changedPasswordLogin, isTrue);
      expect(FirebaseAuth.instance.currentUser, isNotNull);

      debugPrint('Login with changed password successful.');

      // 5. Sign out before testing account recovery.
      await FirebaseAuth.instance.signOut();

      // 6. Incorrect security answers should be rejected.
      final incorrectAnswers = Map<String, String>.from(
        securityAnswers,
      );

      incorrectAnswers['security_q1'] = 'incorrect-answer';

      await expectLater(
        authService.verifySecurityAnswers(
          username,
          incorrectAnswers,
        ),
        throwsA(isA<Exception>()),
      );

      debugPrint('Incorrect security answers rejected.');

      // 7. Correct answers should return a reset token.
      final resetToken = await authService.verifySecurityAnswers(
        username,
        securityAnswers,
      );

      expect(resetToken, isNotNull);
      expect(resetToken, isNotEmpty);

      debugPrint('Security answers verified successfully.');

      // 8. Reset the password using the returned token.
      await authService.resetPassword(
        username: username,
        newPassword: resetPassword,
        resetToken: resetToken!,
      );

      debugPrint('Password reset successful.');

      // 9. Sign in using the reset password.
      final resetLogin = await authService.signIn(
        username: username,
        password: resetPassword,
      );

      expect(resetLogin, isTrue);
      expect(FirebaseAuth.instance.currentUser, isNotNull);

      debugPrint('Login with reset password successful.');
      debugPrint('All authentication backend tests passed.');
    });
  });
}
