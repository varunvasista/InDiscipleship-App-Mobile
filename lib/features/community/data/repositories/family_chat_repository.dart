import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/family_chat_model.dart';
import '../models/chat_message_model.dart';
import '../../../profile/data/models/user_profile_model.dart';

import '../../../../repositories/notification_repository.dart';

final familyChatRepositoryProvider = Provider((ref) => FamilyChatRepository(
      FirebaseFirestore.instance,
      ref.read(notificationRepositoryProvider),
    ));

class FamilyChatRepository {
  final FirebaseFirestore _firestore;
  final NotificationRepository _notificationRepository;

  FamilyChatRepository(this._firestore, this._notificationRepository);

  Stream<List<FamilyChatModel>> watchMentorFamilyChats(String mentorId) {
    return _firestore
        .collection('family_chats')
        .where('mentorId', isEqualTo: mentorId)
        .snapshots()
        .map((snapshot) {
      final chats = snapshot.docs
          .map((doc) => FamilyChatModel.fromMap(doc.data(), doc.id))
          .toList();

      // Sort client-side: chats with messages first (newest to oldest), then chats without messages
      chats.sort((a, b) {
        if (a.lastMessageAt == null && b.lastMessageAt == null) {
          return b.createdAt.compareTo(a.createdAt);
        }

        if (a.lastMessageAt == null) return 1;
        if (b.lastMessageAt == null) return -1;
        return b.lastMessageAt!.compareTo(a.lastMessageAt!);
      });

      return chats;
    });
  }

  Future<void> setFamilyArchived({
    required String familyId,
    required bool isArchived,
  }) async {
    final batch = _firestore.batch();
    final timestamp = isArchived ? FieldValue.serverTimestamp() : null;
    batch.set(
      _firestore.collection('family_chats').doc(familyId),
      {
        'isArchived': isArchived,
        'archivedAt': timestamp,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    batch.set(
      _firestore.collection('elijah_families').doc(familyId),
      {
        'isArchived': isArchived,
        'archivedAt': timestamp,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  Stream<List<ChatMessageModel>> watchMessages(
      String familyId, UserProfileModel currentUser,
      {DateTime? clearedAt}) {
    _verifyAccess(familyId, currentUser);
    Query<Map<String, dynamic>> query = _firestore
        .collection('family_chats')
        .doc(familyId)
        .collection('messages');

    if (clearedAt != null) {
      query = query.where('createdAt',
          isGreaterThan: Timestamp.fromDate(clearedAt));
    }

    return query.orderBy('createdAt', descending: false).snapshots().map(
        (snapshot) => snapshot.docs
            .map((doc) => ChatMessageModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> clearChat({
    required String chatId,
    required String uid,
  }) async {
    final batch = _firestore.batch();
    final settingsRef = _firestore
        .collection('users')
        .doc(uid)
        .collection('chat_settings')
        .doc(chatId);

    batch.set(
        settingsRef,
        {
          'clearedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true));

    final participantRef = _firestore
        .collection('family_chats')
        .doc(chatId)
        .collection('participants')
        .doc(uid);

    batch.set(
        participantRef,
        {
          'lastReadAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true));

    await batch.commit();
  }

  Stream<DateTime?> watchChatClearTime({
    required String chatId,
    required String uid,
  }) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('chat_settings')
        .doc(chatId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) return null;
      final data = snapshot.data()!;
      final clearedAt = data['clearedAt'];
      if (clearedAt is Timestamp) {
        return clearedAt.toDate();
      }
      return null;
    });
  }

  Future<void> sendMessage({
    required String familyId,
    required UserProfileModel currentUser,
    required String text,
    required MessageType type,
  }) async {
    _verifyAccess(familyId, currentUser);

    final cleanText = text.trim();
    if (cleanText.isEmpty || cleanText.length > 1000) {
      throw Exception("Invalid message length.");
    }

    final batch = _firestore.batch();
    final chatRef = _firestore.collection('family_chats').doc(familyId);
    final messageRef = chatRef.collection('messages').doc();

    final message = {
      'messageId': messageRef.id,
      'senderId': currentUser.uid,
      'senderName': currentUser.fullName,
      'senderRole': currentUser.role,
      'message': cleanText,
      'messageType': type.name,
      'createdAt': FieldValue.serverTimestamp(),
      'deleted': false,
      'isAnnouncement': false,
      'pinned': false,
    };

    batch.set(messageRef, message);

    batch.update(chatRef, {
      'lastMessage': type == MessageType.system
          ? cleanText
          : '${currentUser.fullName}: $cleanText',
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastMessageBy': currentUser.uid,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();

    // Notify other participants and update unread counts
    if (type != MessageType.system) {
      final participantsSnap = await chatRef.collection('participants').get();

      final List<String> recipientIds = [];
      final unreadBatch = _firestore.batch();

      for (var doc in participantsSnap.docs) {
        final participantId = doc.id;
        final isMuted = doc.data()['isMuted'] ?? false;

        if (participantId != currentUser.uid && !isMuted) {
          recipientIds.add(participantId);
          // Increment unread count for recipient
          final participantRef =
              chatRef.collection('participants').doc(participantId);
          unreadBatch.update(participantRef, {
            'unreadCount': FieldValue.increment(1),
          });
        }
      }

      if (recipientIds.isNotEmpty) {
        await unreadBatch.commit();

        String snippet;
        switch (type) {
          case MessageType.image:
            snippet = '📷 Sent a photo';
            break;
          case MessageType.file:
            snippet = '📄 Sent a file';
            break;
          case MessageType.voice:
            snippet = '🎤 Sent a voice message';
            break;
          default:
            snippet = cleanText.length > 120
                ? '${cleanText.substring(0, 117)}...'
                : cleanText;
        }

        await _notificationRepository.sendFamilyChatNotification(
          recipientIds: recipientIds,
          familyId: familyId,
          chatId: familyId,
          messageId: messageRef.id,
          senderId: currentUser.uid,
          senderName: currentUser.fullName,
          messageBody: snippet,
          senderPhotoUrl: currentUser.profileImageUrl,
        );
      }
    }
  }

  Future<void> sendSystemMessage(String familyId, String text) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;

    final batch = _firestore.batch();
    final chatRef = _firestore.collection('family_chats').doc(familyId);
    final messageRef = chatRef.collection('messages').doc();

    batch.set(messageRef, {
      'messageId': messageRef.id,
      'senderId': 'system',
      'senderName': 'System',
      'senderRole': 'system',
      'message': cleanText,
      'messageType': MessageType.system.name,
      'createdAt': FieldValue.serverTimestamp(),
      'deleted': false,
      'isAnnouncement': false,
      'pinned': false,
    });

    batch.update(chatRef, {
      'lastMessage': cleanText,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastMessageBy': 'system',
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<void> softDeleteMessage(
      String familyId, String messageId, UserProfileModel currentUser) async {
    _verifyAccess(familyId, currentUser);

    final messageRef = _firestore
        .collection('family_chats')
        .doc(familyId)
        .collection('messages')
        .doc(messageId);

    final doc = await messageRef.get();
    if (!doc.exists) throw Exception("Message not found");

    final data = doc.data()!;
    final senderId = data['senderId'];
    final type = data['messageType'];

    bool canDelete = false;
    if (senderId == currentUser.uid) {
      canDelete = true; // sender can always delete their own
    } else if (currentUser.role == 'mentor') {
      if (type == MessageType.system.name ||
          type == MessageType.announcement.name) {
        canDelete = true; // mentor can delete system or announcement
      }
    }

    if (!canDelete) {
      throw Exception("Permission denied to delete this message.");
    }

    await messageRef.update({
      'deleted': true,
      'deletedAt': FieldValue.serverTimestamp(),
      'deletedBy': currentUser.uid,
    });
  }

  Future<void> togglePinMessage(String familyId, String messageId,
      UserProfileModel currentUser, bool pin) async {
    _verifyAccess(familyId, currentUser);
    if (currentUser.role != 'mentor') {
      throw Exception("Only mentors can pin or unpin messages.");
    }

    final messageRef = _firestore
        .collection('family_chats')
        .doc(familyId)
        .collection('messages')
        .doc(messageId);

    await messageRef.update({
      'pinned': pin,
    });
  }

  Future<void> updateLastRead(String familyId, String userId) async {
    await _firestore
        .collection('family_chats')
        .doc(familyId)
        .collection('participants')
        .doc(userId)
        .update({
      'lastReadAt': FieldValue.serverTimestamp(),
      'unreadCount': 0,
    });
  }

  void _verifyAccess(String familyId, UserProfileModel user) {
    if (user.role == 'mentor') {
      // In a real app we might check if the family actually belongs to this mentor in DB
      // but the repository requires knowing this. For simplicity we assume if they try
      // to access it they own it, but Firestore rules will truly enforce it.
    } else {
      if (!user.mentorConnected || user.elijahFamilyId != familyId) {
        throw Exception(
            "Access denied: You do not have access to this family chat.");
      }
    }
  }

  Future<void> syncMentorFamilies(String mentorId, String mentorName) async {
    final familiesSnap = await _firestore
        .collection('elijah_families')
        .where('mentorId', isEqualTo: mentorId)
        .get();

    final chatsSnap = await _firestore
        .collection('family_chats')
        .where('mentorId', isEqualTo: mentorId)
        .get();

    final existingChatIds = chatsSnap.docs.map((d) => d.id).toSet();

    for (var doc in familiesSnap.docs) {
      if (!existingChatIds.contains(doc.id)) {
        final familyData = doc.data();
        final batch = _firestore.batch();

        final chatRef = _firestore.collection('family_chats').doc(doc.id);
        batch.set(chatRef, {
          'familyId': doc.id,
          'familyName': familyData['familyName'] ?? '',
          'mentorId': mentorId,
          'mentorName': mentorName,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'memberCount': familyData['memberCount'] ?? 0,
          'isActive': true,
          'isArchived': familyData['isArchived'] ?? false,
          'archivedAt': familyData['archivedAt'],
        });

        final participantRef = chatRef.collection('participants').doc(mentorId);
        batch.set(participantRef, {
          'userId': mentorId,
          'role': 'mentor',
          'joinedAt': FieldValue.serverTimestamp(),
          'isMuted': false,
          'isPinned': false,
        });

        await batch.commit();
      }
    }
  }
}
