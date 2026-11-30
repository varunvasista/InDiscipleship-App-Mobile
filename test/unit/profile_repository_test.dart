import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:indiscipleship/features/profile/data/repositories/profile_repository.dart';
import 'package:indiscipleship/features/profile/data/models/user_profile_model.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late ProfileRepository profileRepo;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    profileRepo = ProfileRepository(firestore: fakeFirestore);
  });

  group('ProfileRepository & UserProfileModel Tests', () {
    test('getUserProfile reads and parses user profile correctly', () async {
      const uid = 'mentor1';
      await fakeFirestore.collection('users').doc(uid).set({
        'fullName': 'Mentor One',
        'username': 'mentor1',
        'language': 'English',
        'journeyType': 'with_mentor',
        'role': 'mentor',
        'availabilityStatus': 'online',
      });

      final profile = await profileRepo.getUserProfile(uid);

      expect(profile.fullName, equals('Mentor One'));
      expect(profile.role, equals('mentor'));
      expect(profile.availabilityStatus, equals('online'));
    });

    test('updateAvailabilityStatus updates firestore immediately', () async {
      const uid = 'mentor1';
      await fakeFirestore.collection('users').doc(uid).set({
        'fullName': 'Mentor One',
        'username': 'mentor1',
        'language': 'English',
        'journeyType': 'with_mentor',
        'role': 'mentor',
      });

      await profileRepo.updateAvailabilityStatus(uid, 'online');

      final doc = await fakeFirestore.collection('users').doc(uid).get();
      expect(doc.data()?['availabilityStatus'], equals('online'));
      expect(doc.data()?['isOnline'], isTrue);
      expect(doc.data()?['availabilityUpdatedAt'], isNotNull);

      await profileRepo.updateAvailabilityStatus(uid, 'offline');
      final offlineDoc = await fakeFirestore.collection('users').doc(uid).get();
      expect(offlineDoc.data()?['availabilityStatus'], equals('offline'));
      expect(offlineDoc.data()?['isOnline'], isFalse);
    });

    test('getUserProfileStream streams updates reactively', () async {
      const uid = 'mentor1';
      await fakeFirestore.collection('users').doc(uid).set({
        'fullName': 'Mentor One',
        'username': 'mentor1',
        'language': 'English',
        'journeyType': 'with_mentor',
        'role': 'mentor',
        'availabilityStatus': 'offline',
      });

      final stream = profileRepo.getUserProfileStream(uid);

      // Verify the stream gets the initial value and then the updated value
      final expectation = expectLater(
        stream,
        emitsInOrder([
          predicate<UserProfileModel>((p) => p.availabilityStatus == 'offline'),
          predicate<UserProfileModel>((p) => p.availabilityStatus == 'online'),
        ]),
      );

      // Trigger update in firestore
      await fakeFirestore.collection('users').doc(uid).update({
        'availabilityStatus': 'online',
      });

      await expectation;
    });
  });
}
