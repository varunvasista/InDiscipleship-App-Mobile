// Provider for onboarding current page index
import 'package:flutter_riverpod/flutter_riverpod.dart';

final onboardingPageProvider = NotifierProvider<OnboardingPageNotifier, int>(
  OnboardingPageNotifier.new,
);

class OnboardingPageNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setState(int value) {
    state = value;
  }
}
