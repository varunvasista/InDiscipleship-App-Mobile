import 'package:cloud_firestore/cloud_firestore.dart';

class FamilyChatModel {
  final String familyId;
  final String familyName;
  final String mentorId;
  final String mentorName;
  final String? familyImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final String? lastMessageBy;
  final int memberCount;
  final bool isActive;
  final bool isArchived;
  final DateTime? archivedAt;

  FamilyChatModel({
    required this.familyId,
    required this.familyName,
    required this.mentorId,
    required this.mentorName,
    this.familyImageUrl,
    required this.createdAt,
    required this.updatedAt,
    this.lastMessage,
    this.lastMessageAt,
    this.lastMessageBy,
    required this.memberCount,
    this.isActive = true,
    this.isArchived = false,
    this.archivedAt,
  });

  factory FamilyChatModel.fromMap(Map<String, dynamic> map, String id) {
    return FamilyChatModel(
      familyId: id,
      familyName: map['familyName'] ?? '',
      mentorId: map['mentorId'] ?? '',
      mentorName: map['mentorName'] ?? '',
      familyImageUrl: map['familyImageUrl'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastMessage: map['lastMessage'],
      lastMessageAt: (map['lastMessageAt'] as Timestamp?)?.toDate(),
      lastMessageBy: map['lastMessageBy'],
      memberCount: map['memberCount'] ?? 0,
      isActive: map['isActive'] ?? true,
      isArchived: map['isArchived'] as bool? ?? false,
      archivedAt: (map['archivedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'familyId': familyId,
      'familyName': familyName,
      'mentorId': mentorId,
      'mentorName': mentorName,
      'familyImageUrl': familyImageUrl,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'lastMessage': lastMessage,
      'lastMessageAt':
          lastMessageAt != null ? FieldValue.serverTimestamp() : null,
      'lastMessageBy': lastMessageBy,
      'memberCount': memberCount,
      'isActive': isActive,
      'isArchived': isArchived,
      'archivedAt': archivedAt != null ? Timestamp.fromDate(archivedAt!) : null,
    };
  }
}
