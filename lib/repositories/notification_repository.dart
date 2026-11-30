import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:developer';
import '../models/notification_model.dart';
import '../features/profile/data/models/user_profile_model.dart';

enum NotificationType {
  communityMessage,
  mentorAccepted,
  familyChanged,
  familyChat,
  lessonStarted,
}

extension NotificationTypeExtension on NotificationType {
  String get stringValue {
    switch (this) {
      case NotificationType.communityMessage:
        return 'community_message';
      case NotificationType.mentorAccepted:
        return 'mentor_request_accepted';
      case NotificationType.familyChanged:
        return 'family_changed';
      case NotificationType.familyChat:
        return 'family_chat';
      case NotificationType.lessonStarted:
        return 'lesson_started';
    }
  }
}

class NotificationRepository {
  Future<void> sendNotification({
    required UserProfileModel recipient,
    required NotificationType type,
    required String title,
    required String body,
    required Map<String, dynamic> payload,
  }) async {
    await sendBulkNotifications(
      recipients: [recipient],
      type: type,
      title: title,
      body: body,
      payload: payload,
    );
  }

  Future<void> sendBulkNotifications({
    required List<UserProfileModel> recipients,
    required NotificationType type,
    required String title,
    required String body,
    required Map<String, dynamic> payload,
  }) async {
    try {
      if (recipients.isEmpty) return;

      final batch = _firestore.batch();
      final processedTokens = <String>{};

      for (final recipient in recipients) {
        if (!recipient.isActive) continue;

        final docRef = _notificationsCollection.doc();

        final hasValidTokens =
            recipient.fcmTokens != null && recipient.fcmTokens!.isNotEmpty;

        // Deduplicate tokens
        final validTokensForRecipient = <String>[];
        if (hasValidTokens) {
          for (final token in recipient.fcmTokens!) {
            if (!processedTokens.contains(token)) {
              validTokensForRecipient.add(token);
              processedTokens.add(token);
            }
          }
        }

        final notificationData = {
          'uid': recipient.uid,
          'title': title,
          'message': body,
          'type': type.stringValue,
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
          if (validTokensForRecipient.isNotEmpty) 'status': 'sending',
          if (validTokensForRecipient.isNotEmpty) 'targetType': 'selectedUsers',
          if (validTokensForRecipient.isNotEmpty)
            'targetValues': [recipient.uid],
          'data': payload,
        };

        batch.set(docRef, notificationData);
      }

      await batch.commit();
      log('Successfully sent bulk notifications to ${recipients.length} recipients');
    } catch (e, st) {
      log('Error sending bulk notifications', error: e, stackTrace: st);
    }
  }

  final FirebaseFirestore _firestore;

  NotificationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _notificationsCollection =>
      _firestore.collection('notifications');

  /// Creates a new notification for a user.
  Future<String> createNotification({
    required String uid,
    required String title,
    required String message,
    required String type,
    Map<String, dynamic>? data,
  }) async {
    final docRef = _notificationsCollection.doc();
    final payload = {
      'uid': uid,
      'title': title,
      'message': message,
      'type': type,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'sending',
      'targetType': 'selectedUsers',
      'targetValues': [uid],
    };
    if (data != null) {
      payload['data'] = data;
    }
    await docRef.set(payload);
    return docRef.id;
  }

  /// Sends an in-app and FCM push notification when a disciple's Elijah Family changes.
  Future<void> sendFamilyChangeNotification({
    required String discipleId,
    required String? oldFamilyId,
    required String? oldFamilyName,
    required String? newFamilyId,
    required String? newFamilyName,
  }) async {
    if (oldFamilyId == newFamilyId) return;

    const title = 'Elijah Family Updated';
    String message;

    if (oldFamilyName != null &&
        oldFamilyName.isNotEmpty &&
        newFamilyName != null &&
        newFamilyName.isNotEmpty) {
      message =
          'Your mentor has moved you from "$oldFamilyName" to "$newFamilyName".';
    } else if (newFamilyName != null && newFamilyName.isNotEmpty) {
      message =
          'Your mentor has added you to the Elijah Family "$newFamilyName".';
    } else {
      message = 'Your mentor has removed you from your Elijah Family.';
    }

    await createNotification(
      uid: discipleId,
      title: title,
      message: message,
      type: 'family_changed',
    );

    // The Cloud Function will now handle fetching FCM tokens because we added 'status': 'sending' and 'targetType': 'selectedUsers'.
    // We do not need to manually update `fcmTokens` anymore.
  }

  /// Gets notifications for a user sorted by createdAt descending.
  Future<List<NotificationModel>> getNotifications(String uid) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (!userDoc.exists) return [];

      final createdAt = userDoc.data()?['createdAt'] as Timestamp?;
      final effectiveCreatedAtDate =
          createdAt?.toDate() ?? DateTime.fromMillisecondsSinceEpoch(0);

      final snapshot =
          await _notificationsCollection.where('uid', isEqualTo: uid).get();

      var docs = snapshot.docs
          .map((doc) => NotificationModel.fromFirestore(doc))
          .where((doc) => doc.createdAt.compareTo(effectiveCreatedAtDate) >= 0)
          .toList();

      docs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return docs;
    } catch (e, st) {
      log('Error fetching notifications', error: e, stackTrace: st);
      return [];
    }
  }

  /// Sends a WhatsApp-style chat notification to family participants.
  Future<void> sendFamilyChatNotification({
    required List<String> recipientIds,
    required String familyId,
    required String chatId,
    required String messageId,
    required String senderId,
    required String senderName,
    required String messageBody,
    String? senderPhotoUrl,
  }) async {
    if (recipientIds.isEmpty) return;

    try {
      final batch = _firestore.batch();

      for (final uid in recipientIds) {
        final docRef = _notificationsCollection.doc();
        batch.set(docRef, {
          'uid': uid,
          'title': senderName,
          'message': messageBody,
          'type': 'family_chat',
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
          'status': 'sending',
          'targetType': 'selectedUsers',
          'targetValues': [uid],
          'deepLink': '/family-chat/$familyId',
          'data': {
            'type': 'family_chat',
            'familyId': familyId,
            'chatId': chatId,
            'messageId': messageId,
            'senderId': senderId,
            'screen': 'family_chat',
            'collapse_key': chatId,
            if (senderPhotoUrl != null) 'senderPhotoUrl': senderPhotoUrl,
          },
        });
      }

      await batch.commit();
      log('Family chat notifications sent to ${recipientIds.length} recipients for message $messageId');
    } catch (e, st) {
      log('Error sending family chat notifications', error: e, stackTrace: st);
    }
  }

  /// Sends a lesson_started notification to eligible disciples in a family.
  Future<void> sendLessonStartedNotification({
    required String mentorId,
    required String familyId,
    required String lessonId,
    required int week,
    required int day,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('elijahFamilyId', isEqualTo: familyId)
          .where('role', isEqualTo: 'disciple')
          .where('mentorConnected', isEqualTo: true)
          .get();

      final eligibleUids = snapshot.docs
          .map((doc) => doc.id)
          .where((uid) => uid != mentorId)
          .toList();

      if (eligibleUids.isEmpty) return;

      final batch = _firestore.batch();
      for (final uid in eligibleUids) {
        final docRef = _notificationsCollection.doc();
        batch.set(docRef, {
          'uid': uid,
          'title': 'Lesson Started',
          'message':
              'Your mentor has started today\'s lesson for your Elijah Family. Tap to begin learning together.',
          'type': 'lesson_started',
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
          'status': 'sending',
          'targetType': 'selectedUsers',
          'targetValues': [uid],
          'deepLink':
              '/season', // or however deep link works, maybe we rely on data payload
          'data': {
            'type': 'lesson_started',
            'familyId': familyId,
            'mentorId': mentorId,
            'lessonId': lessonId,
            'week': week.toString(),
            'day': day.toString(),
            'screen': 'today',
          },
        });
      }

      await batch.commit();
      log('Lesson started notifications sent to ${eligibleUids.length} recipients in family $familyId');
    } catch (e, st) {
      log('Error sending lesson started notifications',
          error: e, stackTrace: st);
    }
  }

  /// Streams notifications for a user.
  Stream<List<NotificationModel>> streamNotifications(String uid) async* {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (!userDoc.exists) {
        yield [];
        return;
      }

      final createdAt = userDoc.data()?['createdAt'] as Timestamp?;
      final effectiveCreatedAtDate =
          createdAt?.toDate() ?? DateTime.fromMillisecondsSinceEpoch(0);

      yield* _notificationsCollection
          .where('uid', isEqualTo: uid)
          .snapshots()
          .map((snapshot) {
        var docs = snapshot.docs
            .map((doc) => NotificationModel.fromFirestore(doc))
            .where(
                (doc) => doc.createdAt.compareTo(effectiveCreatedAtDate) >= 0)
            .toList();
        docs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return docs;
      });
    } catch (e, st) {
      log('Error initiating notification stream', error: e, stackTrace: st);
      yield [];
    }
  }

  /// Marks a specific notification as read (Deprecated, handled locally)
  Future<void> markAsRead(String id) async {
    // Handled via localReadNotificationsProvider instead of Firestore
  }

  /// Marks all notifications as read for a user
  Future<void> markAllAsRead(String uid) async {
    try {
      final batch = _firestore.batch();
      final snapshot = await _notificationsCollection
          .where('uid', isEqualTo: uid)
          .where('isRead', isEqualTo: false)
          .get();

      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {
          'isRead': true,
          'readAt': FieldValue.serverTimestamp(),
        });
      }

      if (snapshot.docs.isNotEmpty) {
        await batch.commit();
      }
    } catch (e, st) {
      log('Error marking all notifications as read', error: e, stackTrace: st);
    }
  }

  /// Clears all notifications for a user
  Future<void> clearAllNotifications(String uid) async {
    try {
      final batch = _firestore.batch();
      final snapshot =
          await _notificationsCollection.where('uid', isEqualTo: uid).get();

      // Firestore limits batches to 500 operations. We'll handle up to 500 for now.
      // If there are more than 500, we could loop, but for notifications this should be fine.
      int count = 0;
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
        count++;
        if (count >= 500) break;
      }

      if (snapshot.docs.isNotEmpty) {
        await batch.commit();
      }
    } catch (e, st) {
      log('Error clearing all notifications', error: e, stackTrace: st);
    }
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository();
});

final userNotificationsStreamProvider =
    StreamProvider.family<List<NotificationModel>, String>((ref, uid) {
  final repo = ref.watch(notificationRepositoryProvider);
  return repo.streamNotifications(uid);
});
