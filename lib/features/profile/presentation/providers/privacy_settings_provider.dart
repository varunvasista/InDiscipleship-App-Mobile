import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/providers/shared_preferences_service_provider.dart';

class PrivacySettingsState {
  final bool receiveMentorMessages;
  final bool receiveCommunityUpdates;
  final String profileVisibility;

  PrivacySettingsState({
    required this.receiveMentorMessages,
    required this.receiveCommunityUpdates,
    required this.profileVisibility,
  });

  PrivacySettingsState copyWith({
    bool? receiveMentorMessages,
    bool? receiveCommunityUpdates,
    String? profileVisibility,
  }) {
    return PrivacySettingsState(
      receiveMentorMessages:
          receiveMentorMessages ?? this.receiveMentorMessages,
      receiveCommunityUpdates:
          receiveCommunityUpdates ?? this.receiveCommunityUpdates,
      profileVisibility: profileVisibility ?? this.profileVisibility,
    );
  }
}

class PrivacySettingsNotifier extends Notifier<PrivacySettingsState> {
  @override
  PrivacySettingsState build() {
    final prefs = ref.watch(sharedPreferencesServiceProvider);

    return PrivacySettingsState(
      receiveMentorMessages: prefs.getPrivacyMentorMsgs(),
      receiveCommunityUpdates: prefs.getPrivacyCommunityUpdates(),
      profileVisibility: prefs.getPrivacyProfileVisibility(),
    );
  }

  Future<void> setReceiveMentorMessages(bool value) async {
    state = state.copyWith(receiveMentorMessages: value);
    final prefs = ref.read(sharedPreferencesServiceProvider);
    await prefs.setPrivacyMentorMsgs(value);
  }

  Future<void> setReceiveCommunityUpdates(bool value) async {
    state = state.copyWith(receiveCommunityUpdates: value);
    final prefs = ref.read(sharedPreferencesServiceProvider);
    await prefs.setPrivacyCommunityUpdates(value);
  }

  Future<void> setProfileVisibility(String value) async {
    state = state.copyWith(profileVisibility: value);
    final prefs = ref.read(sharedPreferencesServiceProvider);
    await prefs.setPrivacyProfileVisibility(value);
  }
}

final privacySettingsProvider =
    NotifierProvider<PrivacySettingsNotifier, PrivacySettingsState>(
  PrivacySettingsNotifier.new,
);
