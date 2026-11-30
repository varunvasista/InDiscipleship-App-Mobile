import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/features/community/data/repositories/family_chat_repository.dart';
import 'package:indiscipleship/repositories/notification_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late FamilyChatRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FamilyChatRepository(
      firestore,
      NotificationRepository(firestore: firestore),
    );
  });

  test('archive state is written to both family and chat documents', () async {
    await firestore.collection('elijah_families').doc('family-1').set({
      'mentorId': 'mentor-1',
    });
    await firestore.collection('family_chats').doc('family-1').set({
      'mentorId': 'mentor-1',
    });

    await repository.setFamilyArchived(
      familyId: 'family-1',
      isArchived: true,
    );

    expect(
      (await firestore.collection('elijah_families').doc('family-1').get())
          .data()?['isArchived'],
      isTrue,
    );
    expect(
      (await firestore.collection('family_chats').doc('family-1').get())
          .data()?['isArchived'],
      isTrue,
    );

    await repository.setFamilyArchived(
      familyId: 'family-1',
      isArchived: false,
    );
    expect(
      (await firestore.collection('elijah_families').doc('family-1').get())
          .data()?['isArchived'],
      isFalse,
    );
    expect(
      (await firestore.collection('family_chats').doc('family-1').get())
          .data()?['isArchived'],
      isFalse,
    );
  });
}
