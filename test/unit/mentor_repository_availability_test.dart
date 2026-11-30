import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/features/mentor/data/repositories/mentor_repository.dart';
import 'package:indiscipleship/features/mentor/providers/mentor_providers.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late ProviderContainer container;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    container = ProviderContainer(
      overrides: [
        mentorRepositoryProvider.overrideWith(
          (ref) => MentorRepository(ref, firestore: firestore),
        ),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('reads online status from the mentor availability field', () async {
    await firestore.collection('users').doc('mentor1').set({
      'availabilityStatus': 'online',
    });

    final isOnline = await container
        .read(mentorRepositoryProvider)
        .isMentorOnline('mentor1');

    expect(isOnline, isTrue);
  });

  test('reads offline status from the mentor availability field', () async {
    await firestore.collection('users').doc('mentor1').set({
      'availabilityStatus': 'offline',
    });

    final isOnline = await container
        .read(mentorRepositoryProvider)
        .isMentorOnline('mentor1');

    expect(isOnline, isFalse);
  });

  test('uses the legacy online flag when availability status is absent',
      () async {
    await firestore.collection('users').doc('mentor1').set({
      'isOnline': true,
    });

    final isOnline = await container
        .read(mentorRepositoryProvider)
        .isMentorOnline('mentor1');

    expect(isOnline, isTrue);
  });

  test('does not silently treat an unset status as offline', () async {
    await firestore.collection('users').doc('mentor1').set({
      'role': 'mentor',
    });

    await expectLater(
      container.read(mentorRepositoryProvider).isMentorOnline('mentor1'),
      throwsA(isA<StateError>()),
    );
  });
}
