import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageType {
  text,
  system,
  image, // Future support
  file, // Future support
  voice, // Future support
  announcement // Future support
}

class ChatMessageModel {
  final String messageId;
  final String senderId;
  final String senderName;
  final String senderRole;
  final String message;
  final MessageType messageType;
  final DateTime createdAt;
  final bool deleted;
  final DateTime? deletedAt;
  final String? deletedBy;
  final bool isAnnouncement;
  final bool pinned;
  final DateTime? visibleUntil;

  ChatMessageModel({
    required this.messageId,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.message,
    required this.messageType,
    required this.createdAt,
    this.deleted = false,
    this.deletedAt,
    this.deletedBy,
    this.isAnnouncement = false,
    this.pinned = false,
    this.visibleUntil,
  });

  factory ChatMessageModel.fromMap(Map<String, dynamic> map, String id) {
    return ChatMessageModel(
      messageId: id,
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      senderRole: map['senderRole'] ?? '',
      message: map['message'] ?? '',
      messageType: _messageTypeFromString(map['messageType']),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      deleted: map['deleted'] ?? false,
      deletedAt: (map['deletedAt'] as Timestamp?)?.toDate(),
      deletedBy: map['deletedBy'],
      isAnnouncement: map['isAnnouncement'] ?? false,
      pinned: map['pinned'] ?? false,
      visibleUntil: (map['visibleUntil'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'messageId': messageId,
      'senderId': senderId,
      'senderName': senderName,
      'senderRole': senderRole,
      'message': message,
      'messageType': messageType.name,
      'createdAt': FieldValue.serverTimestamp(),
      'deleted': deleted,
      if (deleted) 'deletedAt': FieldValue.serverTimestamp(),
      'deletedBy': deletedBy,
      'isAnnouncement': isAnnouncement,
      'pinned': pinned,
      'visibleUntil':
          visibleUntil != null ? Timestamp.fromDate(visibleUntil!) : null,
    };
  }

  static MessageType _messageTypeFromString(String? type) {
    switch (type) {
      case 'system':
        return MessageType.system;
      case 'image':
        return MessageType.image;
      case 'file':
        return MessageType.file;
      case 'voice':
        return MessageType.voice;
      case 'announcement':
        return MessageType.announcement;
      case 'text':
      default:
        return MessageType.text;
    }
  }
}

class ChatParticipantModel {
  final String userId;
  final String role;
  final DateTime joinedAt;
  final DateTime? lastReadAt;
  final bool isMuted;
  final bool isPinned;

  ChatParticipantModel({
    required this.userId,
    required this.role,
    required this.joinedAt,
    this.lastReadAt,
    this.isMuted = false,
    this.isPinned = false,
  });

  factory ChatParticipantModel.fromMap(Map<String, dynamic> map, String id) {
    return ChatParticipantModel(
      userId: id,
      role: map['role'] ?? '',
      joinedAt: (map['joinedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastReadAt: (map['lastReadAt'] as Timestamp?)?.toDate(),
      isMuted: map['isMuted'] ?? false,
      isPinned: map['isPinned'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'role': role,
      'joinedAt': FieldValue.serverTimestamp(),
      'lastReadAt': lastReadAt != null ? FieldValue.serverTimestamp() : null,
      'isMuted': isMuted,
      'isPinned': isPinned,
    };
  }
}
