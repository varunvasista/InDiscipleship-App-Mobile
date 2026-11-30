import 'dart:async';
import 'package:flutter/foundation.dart';

/// Controller handling the timing logic of the Splash Screen.
/// Triggers a callback after a 3-second duration to perform navigation.
class SplashController {
  final VoidCallback onTimerFinished;
  Timer? _timer;

  SplashController({required this.onTimerFinished});

  /// Starts the 5-second timer.
  void startTimer() {
    _timer = Timer(const Duration(seconds: 5), onTimerFinished);
  }

  /// Cancels active timers to prevent memory leaks.
  void dispose() {
    _timer?.cancel();
  }
}
