// Provider for sign‑in password visibility
import 'package:flutter_riverpod/flutter_riverpod.dart';

final signInPasswordVisibilityProvider =
    NotifierProvider<SignInPasswordVisibilityNotifier, bool>(
  SignInPasswordVisibilityNotifier.new,
);

class SignInPasswordVisibilityNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setState(bool value) {
    state = value;
  }
}
