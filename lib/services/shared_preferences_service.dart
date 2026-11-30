import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesService {
  final SharedPreferences _prefs;

  SharedPreferencesService(this._prefs);

  // Theme Mode
  String? getThemeMode() => _prefs.getString('theme_mode');
  Future<bool> setThemeMode(String themeMode) =>
      _prefs.setString('theme_mode', themeMode);

  // Onboarding completed
  bool isOnboardingCompleted() =>
      _prefs.getBool('onboarding_completed') ?? false;
  Future<bool> setOnboardingCompleted(bool value) =>
      _prefs.setBool('onboarding_completed', value);

  // Selected language
  String? getSelectedLanguage() => _prefs.getString('selected_language');
  Future<bool> setSelectedLanguage(String language) =>
      _prefs.setString('selected_language', language);

  // Selected locale
  String? getSelectedLocale() => _prefs.getString('selected_locale');
  Future<bool> setSelectedLocale(String locale) =>
      _prefs.setString('selected_locale', locale);

  // Selected age group
  String? getSelectedAgeGroup() => _prefs.getString('selected_age_group');
  Future<bool> setSelectedAgeGroup(String ageGroup) =>
      _prefs.setString('selected_age_group', ageGroup);

  // Allow notifications
  bool isNotificationsAllowed() =>
      _prefs.getBool('allow_notifications') ?? false;
  Future<bool> setNotificationsAllowed(bool value) =>
      _prefs.setBool('allow_notifications', value);

  // Privacy Settings
  bool getPrivacyMentorMsgs() => _prefs.getBool('privacy_mentor_msgs') ?? true;
  Future<bool> setPrivacyMentorMsgs(bool value) =>
      _prefs.setBool('privacy_mentor_msgs', value);

  bool getPrivacyCommunityUpdates() =>
      _prefs.getBool('privacy_community_updates') ?? true;
  Future<bool> setPrivacyCommunityUpdates(bool value) =>
      _prefs.setBool('privacy_community_updates', value);

  String getPrivacyProfileVisibility() =>
      _prefs.getString('privacy_profile_visibility') ?? 'community_only';
  Future<bool> setPrivacyProfileVisibility(String value) =>
      _prefs.setString('privacy_profile_visibility', value);
}
