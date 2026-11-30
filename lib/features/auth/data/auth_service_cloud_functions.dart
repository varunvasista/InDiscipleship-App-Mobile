import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Firebase Custom Token authentication service.
/// Uses Cloud Functions for all sensitive operations to ensure security.
class AuthService {
  final FirebaseFunctions _functions;
  final FirebaseAuth _auth;

  AuthService({FirebaseFunctions? functions, FirebaseAuth? auth})
      : _functions = functions ?? FirebaseFunctions.instance,
        _auth = auth ?? FirebaseAuth.instance;

  // ---------------------------------------------------------------------------
  // Username Availability
  // ---------------------------------------------------------------------------

  /// Checks if a username is available (case-insensitive).
  /// Returns `true` if the username is NOT taken.
  Future<bool> isUsernameAvailable(String username) async {
    final normalised = username.trim().toLowerCase();
    if (normalised.isEmpty) return false;

    try {
      final callable = _functions.httpsCallable('isUsernameAvailable');
      final result = await callable.call({'username': normalised});
      return result.data['available'] as bool;
    } catch (e) {
      return false;
    }
  }

  /// Verifies a user's security answers.
  /// Returns `true` if all answers match the stored data perfectly.
  Future<bool> verifySecurityAnswers(
      String username, Map<String, String> answers) async {
    final normalised = username.trim().toLowerCase();
    if (normalised.isEmpty) return false;

    try {
      final callable = _functions.httpsCallable('verifySecurityQuestions');
      final result = await callable.call({
        'username': normalised,
        'answers': answers,
      });
      return result.data['success'] == true;
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'resource-exhausted') {
        throw Exception(e.message ?? 'Too many failed attempts.');
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Sign Up
  // ---------------------------------------------------------------------------

  /// Creates a new user via Cloud Functions and logs them in with Custom Token.
  Future<void> signUp({
    required String fullName,
    required String username,
    required String password,
    required String language,
    required String ageGroup,
    required String country,
    required bool acceptedTerms,
    required Map<String, String> securityAnswers,
  }) async {
    try {
      final callable = _functions.httpsCallable('registerUser');
      final result = await callable.call({
        'fullName': fullName,
        'username': username,
        'password': password,
        'language': language,
        'ageGroup': ageGroup,
        'country': country,
        'acceptedTerms': acceptedTerms,
        'securityAnswers': securityAnswers,
      });

      final token = result.data['token'] as String?;
      if (token != null) {
        await _auth.signInWithCustomToken(token);
      } else {
        throw Exception('Sign up failed: No token returned');
      }
    } on FirebaseFunctionsException catch (e) {
      throw Exception(e.message ?? 'Registration failed');
    } catch (e) {
      throw Exception('An error occurred during registration');
    }
  }

  // ---------------------------------------------------------------------------
  // Sign In
  // ---------------------------------------------------------------------------

  /// Verifies credentials via Cloud Functions and signs in via Custom Token.
  /// Returns `true` if successful.
  Future<bool> signIn({
    required String username,
    required String password,
  }) async {
    try {
      final callable = _functions.httpsCallable('loginUser');
      final result = await callable.call({
        'username': username,
        'password': password,
      });

      final token = result.data['token'] as String?;
      if (token != null) {
        await _auth.signInWithCustomToken(token);
        return true;
      }
      return false;
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'resource-exhausted') {
        throw Exception(e.message ?? 'Too many failed attempts.');
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Change / Reset Password
  // ---------------------------------------------------------------------------

  /// Updates the user's password via Cloud Functions.
  /// Used when the user is already authenticated.
  Future<void> changePassword({
    required String username,
    required String newPassword,
  }) async {
    try {
      final callable = _functions.httpsCallable('resetPassword');
      await callable.call({
        'username': username,
        'newPassword': newPassword,
      });
    } on FirebaseFunctionsException catch (e) {
      throw Exception(e.message ?? 'Failed to change password');
    } catch (e) {
      throw Exception('An error occurred');
    }
  }

  /// Resets the user's password via Cloud Functions.
  /// Used for forgot password flows.
  Future<void> resetPassword({
    required String username,
    required String newPassword,
  }) async {
    try {
      final callable = _functions.httpsCallable('resetPassword');
      await callable.call({
        'username': username,
        'newPassword': newPassword,
      });
    } on FirebaseFunctionsException catch (e) {
      throw Exception(e.message ?? 'Failed to reset password');
    } catch (e) {
      throw Exception('An error occurred');
    }
  }

  // ---------------------------------------------------------------------------
}
