import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:indiscipleship/features/auth/data/auth_service.dart';

/// Centralized provider for listening to Firebase Auth state changes.
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

/// Centralized provider for getting the current authenticated user's ID.
final currentUserIdProvider = Provider<String?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.value?.uid;
});

/// Provides the singleton AuthService instance.
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

/// Loading state for sign-up / sign-in operations.
class AuthLoadingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setState(bool value) {
    state = value;
  }
}

final authLoadingProvider = NotifierProvider<AuthLoadingNotifier, bool>(
  AuthLoadingNotifier.new,
);

/// Real-time username validation error message (null = no error).
class UsernameErrorNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setState(String? value) {
    state = value;
  }
}

final usernameErrorProvider = NotifierProvider<UsernameErrorNotifier, String?>(
  UsernameErrorNotifier.new,
);

/// Indicates if the username is verified as available.
class UsernameAvailableNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setState(bool value) {
    state = value;
  }
}

final usernameAvailableProvider =
    NotifierProvider<UsernameAvailableNotifier, bool>(
  UsernameAvailableNotifier.new,
);

/// State for the terms and conditions checkbox
class AcceptedTermsNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setState(bool value) {
    state = value;
  }
}

final acceptedTermsProvider = NotifierProvider<AcceptedTermsNotifier, bool>(
  AcceptedTermsNotifier.new,
);

/// Sign-in error message (null = no error).
class SignInErrorNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setState(String? value) {
    state = value;
  }
}

final signInErrorProvider = NotifierProvider<SignInErrorNotifier, String?>(
  SignInErrorNotifier.new,
);
