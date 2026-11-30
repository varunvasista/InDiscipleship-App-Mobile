import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import '../data/repositories/profile_repository.dart';
import '../data/models/user_profile_model.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

final profileProvider = FutureProvider<UserProfileModel>((ref) async {
  final repository = ref.read(profileRepositoryProvider);
  final prefs = ref.read(sharedPreferencesProvider);
  final username = prefs.getString('current_username');

  if (username == null || username.isEmpty) {
    return UserProfileModel(
      fullName: 'Guest',
      username: 'Guest',
      language: 'English',
      journeyType: '',
    );
  }

  final profile = await repository.getUserProfile(username.toLowerCase());
  await prefs.setString('journey_type', profile.journeyType);
  return profile;
});

final userProfileStreamProvider = StreamProvider<UserProfileModel>((ref) {
  final repository = ref.watch(profileRepositoryProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  final username = prefs.getString('current_username');

  if (username == null || username.isEmpty) {
    return Stream.value(UserProfileModel(
      fullName: 'Guest',
      username: 'Guest',
      language: 'English',
      journeyType: '',
    ));
  }

  return repository.getUserProfileStream(username.toLowerCase());
});

String homeRouteForProfile(UserProfileModel profile) {
  if (profile.role == 'mentor') {
    return '/mentor-home';
  }
  if (profile.role == 'admin') {
    return '/admin';
  }
  if (profile.journeyType == 'without_mentor') {
    return '/wm-dashboard';
  }
  if (profile.journeyType == 'with_mentor') {
    return '/dashboard';
  }
  return '/journey-selection';
}

final currentHomeRouteProvider = Provider<String>((ref) {
  final profileAsync = ref.watch(userProfileStreamProvider);
  return profileAsync.maybeWhen(
    data: homeRouteForProfile,
    orElse: () => '/dashboard',
  );
});
