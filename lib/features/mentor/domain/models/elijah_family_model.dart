import 'package:cloud_firestore/cloud_firestore.dart';

class ElijahFamilyModel {
  final String id;
  final String mentorId;
  final String familyName;
  final String? description;
  final int memberCount;
  final int maxMembers;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final DateTime? lastActivityAt;
  final String? createdBy;

  const ElijahFamilyModel({
    required this.id,
    required this.mentorId,
    required this.familyName,
    this.description,
    this.memberCount = 0,
    this.maxMembers = 6, // Optional capacity
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
    this.lastActivityAt,
    this.createdBy,
  });

  factory ElijahFamilyModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ElijahFamilyModel(
      id: doc.id,
      mentorId: data['mentorId'] as String? ?? '',
      familyName: data['familyName'] as String? ?? '',
      description: data['description'] as String?,
      memberCount: data['memberCount'] as int? ?? 0,
      maxMembers: 6, // Forced to 6 to override any existing 12 values
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      isActive: data['isActive'] as bool? ?? true,
      lastActivityAt: data['lastActivityAt'] != null
          ? (data['lastActivityAt'] as Timestamp).toDate()
          : null,
      createdBy: data['createdBy'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'mentorId': mentorId,
      'familyName': familyName,
      'description': description,
      'memberCount': memberCount,
      'maxMembers': maxMembers,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
      'lastActivityAt':
          lastActivityAt != null ? Timestamp.fromDate(lastActivityAt!) : null,
      'createdBy': createdBy,
    };
  }

  ElijahFamilyModel copyWith({
    String? id,
    String? mentorId,
    String? familyName,
    String? description,
    int? memberCount,
    int? maxMembers,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    DateTime? lastActivityAt,
    String? createdBy,
  }) {
    return ElijahFamilyModel(
      id: id ?? this.id,
      mentorId: mentorId ?? this.mentorId,
      familyName: familyName ?? this.familyName,
      description: description ?? this.description,
      memberCount: memberCount ?? this.memberCount,
      maxMembers: maxMembers ?? this.maxMembers,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
      createdBy: createdBy ?? this.createdBy,
    );
  }
}
