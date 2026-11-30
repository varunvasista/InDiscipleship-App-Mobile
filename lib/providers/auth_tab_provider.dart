// Provider for active authentication tab (signIn or signUp)
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authTabProvider = NotifierProvider<AuthTabNotifier, String>(
  AuthTabNotifier.new,
);

class AuthTabNotifier extends Notifier<String> {
  @override
  String build() => 'signUp';

  void setState(String value) {
    state = value;
  }
}
