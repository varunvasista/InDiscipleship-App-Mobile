import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/features/profile/data/models/user_profile_model.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';

void main() {
  UserProfileModel profile({
    String role = 'disciple',
    String journeyType = 'with_mentor',
    bool mentorConnected = false,
    String? mentorRequestStatus,
  }) {
    return UserProfileModel(
      fullName: 'Test User',
      username: 'test-user',
      language: 'English',
      journeyType: journeyType,
      role: role,
      mentorConnected: mentorConnected,
      mentorRequestStatus: mentorRequestStatus,
    );
  }

  test('Home stays on the dashboard while a disciple is finding a mentor', () {
    expect(homeRouteForProfile(profile()), '/dashboard');
  });

  test('Home stays on the dashboard while a mentor request is pending', () {
    expect(
      homeRouteForProfile(
        profile(mentorRequestStatus: 'pending'),
      ),
      '/dashboard',
    );
  });

  test('Home preserves the existing role and journey destinations', () {
    expect(homeRouteForProfile(profile(role: 'mentor')), '/mentor-home');
    expect(homeRouteForProfile(profile(role: 'admin')), '/admin');
    expect(
      homeRouteForProfile(profile(journeyType: 'without_mentor')),
      '/wm-dashboard',
    );
    expect(
      homeRouteForProfile(profile(journeyType: '')),
      '/journey-selection',
    );
  });
}
