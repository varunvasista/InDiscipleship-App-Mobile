import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/features/events/data/repositories/community_event_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late CommunityEventRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = CommunityEventRepository(firestore: firestore);
  });

  test('only emits events between now and seven days from now', () async {
    final now = DateTime.now();
    await firestore.collection('events').doc('upcoming').set({
      'title': 'Upcoming',
      'eventDateTime': Timestamp.fromDate(now.add(const Duration(days: 2))),
      'registrationLink': 'https://example.com/register',
      'price': 19.99,
    });
    await firestore.collection('events').doc('too-far').set({
      'title': 'Too far',
      'eventDateTime': Timestamp.fromDate(now.add(const Duration(days: 8))),
      'registrationLink': 'https://example.com/register',
    });
    await firestore.collection('events').doc('past').set({
      'title': 'Past',
      'eventDateTime':
          Timestamp.fromDate(now.subtract(const Duration(hours: 1))),
      'registrationLink': 'https://example.com/register',
    });

    final events = await repository.watchUpcomingEvents().first;

    expect(events.map((event) => event.id), ['upcoming']);
    expect(events.single.title, 'Upcoming');
    expect(events.single.registrationLink, 'https://example.com/register');
    expect(events.single.price, 19.99);
  });

  test('treats a missing price as free', () async {
    await firestore.collection('events').doc('free').set({
      'title': 'Free event',
      'eventDateTime':
          Timestamp.fromDate(DateTime.now().add(const Duration(days: 1))),
      'registrationLink': 'https://example.com/register',
      'price': null,
    });

    final events = await repository.watchUpcomingEvents().first;

    expect(events.single.price, isNull);
  });
}
