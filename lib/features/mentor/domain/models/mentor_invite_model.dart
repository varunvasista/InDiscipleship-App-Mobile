import 'package:cloud_firestore/cloud_firestore.dart';

enum InviteStatus { pending, accepted, rejected, cancelled }

class MentorInviteModel {
  final String id;
  final String mentorId;
  final String discipleId;
  final String discipleName;
  final String? profileImageUrl;
  final String journeyLevel;
  final DateTime requestedAt;
  final InviteStatus status;

  const MentorInviteModel({
    required this.id,
    required this.mentorId,
    required this.discipleId,
    required this.discipleName,
    this.profileImageUrl,
    required this.journeyLevel,
    required this.requestedAt,
    required this.status,
  });

  factory MentorInviteModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String discipleName,
    String? profileImageUrl,
    String journeyLevel,
  ) {
    final data = doc.data()!;
    final reqAtRaw = data['requestedAt'];
    DateTime parsedRequestedAt;
    if (reqAtRaw is Timestamp) {
      parsedRequestedAt = reqAtRaw.toDate();
    } else if (reqAtRaw is String) {
      parsedRequestedAt = DateTime.tryParse(reqAtRaw) ?? DateTime.now();
    } else {
      parsedRequestedAt = DateTime.now();
    }

    final statusStr = data['status'] as String? ?? 'pending';
    final parsedStatus = InviteStatus.values.firstWhere(
      (e) => e.name == statusStr,
      orElse: () => InviteStatus.pending,
    );

    return MentorInviteModel(
      id: doc.id,
      mentorId: data['mentorId'] as String? ?? '',
      discipleId: data['discipleId'] as String? ?? '',
      discipleName: discipleName,
      profileImageUrl: profileImageUrl,
      journeyLevel: journeyLevel,
      requestedAt: parsedRequestedAt,
      status: parsedStatus,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'mentorId': mentorId,
      'discipleId': discipleId,
      'status': status.name,
      'requestedAt': Timestamp.fromDate(requestedAt),
      'createdAt': Timestamp.fromDate(requestedAt),
      'updatedAt': Timestamp.now(),
    };
  }
}
