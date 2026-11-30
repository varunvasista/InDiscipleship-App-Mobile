import 'package:cloud_firestore/cloud_firestore.dart';

class Attendance {
  final String id;
  final String mentorId;
  final String discipleId;
  final int week;
  final int day;
  final bool present;
  final DateTime markedAt;

  Attendance({
    required this.id,
    required this.mentorId,
    required this.discipleId,
    required this.week,
    required this.day,
    required this.present,
    required this.markedAt,
  });

  factory Attendance.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Attendance(
      id: doc.id,
      mentorId: data['mentorId'] ?? '',
      discipleId: data['discipleId'] ?? '',
      week: data['week'] ?? 1,
      day: data['day'] ?? 1,
      present: data['present'] ?? false,
      markedAt: (data['markedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'mentorId': mentorId,
      'discipleId': discipleId,
      'week': week,
      'day': day,
      'present': present,
      'markedAt': Timestamp.fromDate(markedAt),
    };
  }
}
