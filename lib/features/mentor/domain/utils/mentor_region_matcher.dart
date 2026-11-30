import '../models/mentor_model.dart';

const Map<String, String> _countryToRegion = {
  'united states': 'north america',
  'united states of america': 'north america',
  'usa': 'north america',
  'us': 'north america',
  'canada': 'north america',
  'mexico': 'north america',
  'brazil': 'south america',
  'argentina': 'south america',
  'colombia': 'south america',
  'united kingdom': 'europe',
  'uk': 'europe',
  'germany': 'europe',
  'france': 'europe',
  'italy': 'europe',
  'nigeria': 'africa',
  'south africa': 'africa',
  'kenya': 'africa',
  'egypt': 'africa',
  'india': 'asia',
  'china': 'asia',
  'japan': 'asia',
  'south korea': 'asia',
  'philippines': 'asia',
  'australia': 'oceania',
  'new zealand': 'oceania',
  'united arab emirates': 'middle east',
  'uae': 'middle east',
  'saudi arabia': 'middle east',
  'israel': 'middle east',
};

bool mentorMatchesRegion(MentorModel mentor, String selectedRegion) {
  final normalizedRegion = _normalizeLocation(selectedRegion);
  for (final location in [mentor.region, mentor.country]) {
    if (location == null || location.trim().isEmpty) continue;

    final normalizedLocation = _normalizeLocation(location);
    if (normalizedLocation == normalizedRegion ||
        _countryToRegion[normalizedLocation] == normalizedRegion) {
      return true;
    }
  }
  return false;
}

String _normalizeLocation(String value) =>
    value.trim().toLowerCase().replaceAll('.', '');
