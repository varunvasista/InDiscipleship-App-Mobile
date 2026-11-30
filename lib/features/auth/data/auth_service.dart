// import 'dart:convert';
// import 'dart:math';
import 'package:cloud_functions/cloud_functions.dart';
// import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Firestore-based username authentication service.
/// Passwords are hashed with SHA-256 + a per-user random salt.
class AuthService {
  final FirebaseFunctions _functions;
  // final FirebaseAuth _auth;

  AuthService({
    FirebaseFunctions? functions,
    FirebaseAuth? auth,
  }) : _functions = functions ?? FirebaseFunctions.instance;
  // _auth = auth ?? FirebaseAuth.instance;

// class AuthService {
//   final FirebaseFirestore _firestore;
//   final FirebaseFunctions _functions;
//   // final FirebaseAuth _auth;

//   AuthService({
//     FirebaseFunctions? functions,
//     FirebaseAuth? auth,
//     FirebaseFirestore? firestore,
//   })  : _firestore = firestore ?? FirebaseFirestore.instance,
//         _functions = functions ?? FirebaseFunctions.instance;
//   // _auth = auth ?? FirebaseAuth.instance;

  // CollectionReference<Map<String, dynamic>> get _usersCollection =>
  //     _firestore.collection('users');

  // ---------------------------------------------------------------------------
  // Password Hashing
  // ---------------------------------------------------------------------------

  /// Generates a random 16-byte hex salt.
  // String _generateSalt() {
  //   final random = Random.secure();
  //   final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  //   return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  // }

  // /// Hashes a password with the given salt using SHA-256.
  // String _hashPassword(String password, String salt) {
  //   final bytes = utf8.encode('$salt$password');
  //   return sha256.convert(bytes).toString();
  // }

  // ---------------------------------------------------------------------------
  // Username Availability
  // ---------------------------------------------------------------------------

  /// Checks if a username is available (case-insensitive).
  /// Returns `true` if the username is NOT taken.
  Future<bool> isUsernameAvailable(String username) async {
    final normalised = username.trim().toLowerCase();
    if (normalised.isEmpty) return false;

    final callable = _functions.httpsCallable('isUsernameAvailable');
    final result = await callable.call({'username': normalised});
    final data = result.data;
    if (data is! Map || data['available'] is! bool) {
      throw StateError('Username lookup returned an invalid response.');
    }
    return data['available'] as bool;
  }

  /// Checks whether an account exists and is active for password recovery.
  Future<bool> accountExistsForRecovery(String username) async {
    final normalised = username.trim().toLowerCase();
    if (normalised.isEmpty) return false;

    final callable = _functions.httpsCallable('accountExistsForRecovery');
    final result = await callable.call({'username': normalised});
    final data = result.data;
    if (data is! Map || data['exists'] is! bool) {
      throw StateError('Account recovery lookup returned an invalid response.');
    }
    return data['exists'] as bool;
  }

  /// Verifies a user's security answers.
  /// Returns the reset token if the answers match, otherwise `null`.
  Future<String?> verifySecurityAnswers(
    String username,
    Map<String, String> answers,
  ) async {
    final normalised = username.trim().toLowerCase();

    if (normalised.isEmpty || answers.isEmpty) {
      return null;
    }

    try {
      final callable = _functions.httpsCallable('verifySecurityQuestions');

      final result = await callable.call({
        'username': normalised,
        'answers': answers.map(
          (key, value) => MapEntry(key, value.trim().toLowerCase()),
        ),
      });

      if (result.data is Map &&
          result.data['success'] == true &&
          result.data['resetToken'] is String) {
        return result.data['resetToken'] as String;
      }

      return null;
    } on FirebaseFunctionsException catch (e, stackTrace) {
      debugPrint('Security verification failed: ${e.code}');
      debugPrint('Message: ${e.message}');
      debugPrintStack(stackTrace: stackTrace);

      if (e.code == 'resource-exhausted') {
        throw Exception(
          e.message ?? 'Too many failed attempts. Try again later.',
        );
      }

      if (e.code == 'permission-denied' || e.code == 'unauthenticated') {
        throw Exception(
          'Security verification is not authorized. Please try again.',
        );
      }

      throw Exception(
        e.message ?? 'Unable to verify your security answers.',
      );
    } catch (e, stackTrace) {
      debugPrint('Unexpected verification error: $e');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // Sign Up
  // ---------------------------------------------------------------------------

  /// Creates a new user via Cloud Functions and logs them in with Custom Token.
  /// Throws [Exception] if the username is already taken.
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
    final trimmedUsername = username.trim();
    final normalised = trimmedUsername.toLowerCase();

    if (normalised.isEmpty) throw Exception('Username is required');

    try {
      // Force initialization of FirebaseAuth on Web to prevent JS SDK makeAuthHeaders error
      final _ = FirebaseAuth.instance;
      final functions = FirebaseFunctions.instance;
      final callable = functions.httpsCallable('registerUser');

      final result = await callable.call({
        'fullName': fullName.trim(),
        'username': normalised,
        'password': password,
        'language': language,
        'ageGroup': ageGroup,
        'country': country,
        'acceptedTerms': acceptedTerms,
        'securityAnswers': securityAnswers,
      });

      final success = result.data['success'] == true;
      final token = result.data['token'] as String?;
      final firebaseUid = result.data['firebaseUid'] as String?;

      if (success && token != null && firebaseUid != null) {
        // Authenticate with Firebase using the Custom Token
        await FirebaseAuth.instance.signInWithCustomToken(token);

        // Wait until FirebaseAuth.currentUser is available
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser == null) {
          throw Exception(
              'Firebase Authentication failed to establish a session.');
        }

        // Verify the authenticated UID matches the returned firebaseUid (stored in Firestore)
        if (currentUser.uid != firebaseUid) {
          await FirebaseAuth.instance.signOut();
          throw Exception('Identity verification failed. UID mismatch.');
        }
      } else {
        throw Exception('Sign up failed: Invalid response from server.');
      }
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'already-exists') {
        throw Exception('Username not available');
      }
      throw Exception(e.message ?? 'Registration failed');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-custom-token') {
        throw Exception('Invalid authentication token received.');
      }
      throw Exception('Authentication failed: ${e.message}');
    } catch (e) {
      throw Exception(
          'A network or unexpected error occurred during registration.');
    }
  }

  // ---------------------------------------------------------------------------
  // Sign In
  // ---------------------------------------------------------------------------

  /// Verifies credentials via Cloud Functions and signs in via Custom Token.
  /// Returns `true` if the username exists and the password hash matches.
  Future<bool> signIn({
    required String username,
    required String password,
  }) async {
    final normalised = username.trim().toLowerCase();
    if (normalised.isEmpty) return false;

    try {
      // Force initialization of FirebaseAuth on Web to prevent JS SDK makeAuthHeaders error
      final _ = FirebaseAuth.instance;
      final functions = FirebaseFunctions.instance;
      final callable = functions.httpsCallable('loginUser');

      final result = await callable.call({
        'username': normalised,
        'password': password,
      });

      final success = result.data['success'] == true;
      final token = result.data['token'] as String?;

      if (success && token != null) {
        // Authenticate with Firebase using the Custom Token
        await FirebaseAuth.instance.signInWithCustomToken(token);
        debugPrint("================================");
        debugPrint("Firebase UID: ${FirebaseAuth.instance.currentUser?.uid}");
        debugPrint("================================");

        // Wait until FirebaseAuth.currentUser is available
        if (FirebaseAuth.instance.currentUser == null) {
          throw Exception(
              'Firebase Authentication failed to establish a session.');
        }

        return true;
      }
      return false;
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'resource-exhausted') {
        throw Exception(e.message ?? 'Too many failed attempts.');
      } else if (e.code == 'failed-precondition') {
        throw AccountDeactivatedException(
          e.message ?? 'This account has been deleted.',
        );
      } else if (e.code == 'unauthenticated') {
        return false; // Invalid credentials
      } else if (e.code == 'not-found') {
        return false; // User not found
      }
      throw Exception(e.message ?? 'Cloud Function login failed.');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-custom-token') {
        throw Exception('Invalid authentication token received.');
      }
      throw Exception('Authentication failed: ${e.message}');
    } catch (e) {
      throw Exception('A network or unexpected error occurred during login.');
    }
  }

  /// Deactivates the currently authenticated account through the trusted backend.
  Future<void> deactivateAccount(String username) async {
    final normalised = username.trim().toLowerCase();
    if (normalised.isEmpty) {
      throw ArgumentError.value(username, 'username', 'Username is required.');
    }

    final callable = _functions.httpsCallable('deactivateAccount');
    try {
      final result = await callable.call({'username': normalised});
      if (result.data is! Map || result.data['success'] != true) {
        throw StateError('The account could not be deactivated.');
      }
    } on FirebaseFunctionsException catch (error) {
      if (error.code == 'not-found') {
        throw StateError(
          'The account deactivation service is not deployed. '
          'Deploy the latest Firebase Functions and try again.',
        );
      }
      if (error.code == 'unauthenticated') {
        throw StateError('Your sign-in session expired. Please sign in again.');
      }
      if (error.code == 'permission-denied') {
        throw StateError(
          'Could not verify that you own this account. Please sign in again.',
        );
      }
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // Change Password
  // ---------------------------------------------------------------------------

  /// Updates the user's password in Firestore.
  Future<void> resetPassword({
    required String username,
    required String newPassword,
    required String resetToken,
  }) async {
    final callable = _functions.httpsCallable('resetPassword');

    try {
      final result = await callable.call({
        'username': username.trim().toLowerCase(),
        'newPassword': newPassword,
        'resetToken': resetToken,
      });

      if (result.data is! Map || result.data['success'] != true) {
        throw Exception('Password reset was not completed.');
      }
    } on FirebaseFunctionsException catch (e) {
      debugPrint('Reset password error: ${e.code} - ${e.message}');
      rethrow;
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final callable = _functions.httpsCallable('changePassword');

      final result = await callable.call({
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });

      if (result.data is! Map || result.data['success'] != true) {
        throw Exception('Password change failed.');
      }
    } on FirebaseFunctionsException catch (e) {
      debugPrint('Change password error: ${e.code} - ${e.message}');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
}

class AccountDeactivatedException implements Exception {
  const AccountDeactivatedException(this.message);

  final String message;

  @override
  String toString() => message;
}
