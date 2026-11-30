// Provider for password visibility (sign‑up)
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SignUpPasswordVisibilityNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() {
    state = !state;
  }

  void setState(bool value) {
    state = value;
  }
}

final signUpPasswordVisibilityProvider =
    NotifierProvider<SignUpPasswordVisibilityNotifier, bool>(
  SignUpPasswordVisibilityNotifier.new,
);
