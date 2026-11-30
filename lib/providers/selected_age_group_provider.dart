// Provider for selected age group
import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedAgeGroupProvider =
    NotifierProvider<SelectedAgeGroupNotifier, String?>(
  SelectedAgeGroupNotifier.new,
);

class SelectedAgeGroupNotifier extends Notifier<String?> {
  @override
  String? build() => '18-24';

  void setState(String? value) {
    state = value;
  }
}
