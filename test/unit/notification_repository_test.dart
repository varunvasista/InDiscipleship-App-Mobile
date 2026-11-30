import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:indiscipleship/repositories/notification_repository.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late NotificationRepository notificationRepo;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    notificationRepo = NotificationRepository(firestore: fakeFirestore);
  });

  group('NotificationRepository Tests', () {
    test('createNotification and getNotifications work successfully', () async {
      const uid = 'notifuser';

      // Create user
      await fakeFirestore.collection('users').doc(uid).set({
        'createdAt': DateTime.now(),
      });

      // Create notifications
      final id1 = await notificationRepo.createNotification(
        uid: uid,
        title: 'New Message',
        message: 'Your mentor sent you a message.',
        type: 'mentor',
      );
      final id2 = await notificationRepo.createNotification(
        uid: uid,
        title: 'Daily Prayer',
        message: 'Do not forget your daily prayer.',
        type: 'prayer',
      );

      expect(id1, isNotEmpty);
      expect(id2, isNotEmpty);

      // Verify list
      var list = await notificationRepo.getNotifications(uid);
      expect(list.length, equals(2));
      expect(list.any((n) => n.id == id1 && !n.isRead), isTrue);
      expect(list.any((n) => n.id == id2 && !n.isRead), isTrue);
    });
  });
}
