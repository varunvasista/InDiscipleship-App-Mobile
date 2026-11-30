import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/features/mentor/domain/models/mentor_model.dart';
import 'package:indiscipleship/features/mentor/domain/utils/mentor_region_matcher.dart';

void main() {
  MentorModel mentor({
    String? region,
    String? country,
  }) {
    return MentorModel(
      id: 'mentor-id',
      name: 'Mentor',
      roleKey: 'Mentor',
      yearsOfExperience: 0,
      languageKeys: const [],
      quoteKey: '',
      region: region,
      country: country,
    );
  }

  test('matches a country name to its selected region', () {
    expect(
      mentorMatchesRegion(
        mentor(country: 'United States of America'),
        'North America',
      ),
      isTrue,
    );
  });

  test('matches region names case-insensitively and rejects other regions', () {
    expect(
      mentorMatchesRegion(
        mentor(region: 'north america', country: 'United States'),
        'North America',
      ),
      isTrue,
    );
    expect(
      mentorMatchesRegion(
        mentor(country: 'United States of America'),
        'Europe',
      ),
      isFalse,
    );
  });
}
