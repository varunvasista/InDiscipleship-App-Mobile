import 'package:cloud_firestore/cloud_firestore.dart';

enum SpecialSessionStatus { pending, scheduled, started, completed, rejected }

class SpecialSessionRequestModel {
  final String id;
  final String familyId;
  final String familyName;
  final String mentorId;
  final String discipleId;
  final String discipleName;
  final String lessonId;
  final int week;
  final int day;
  final SpecialSessionStatus status;
  final DateTime requestedAt;
  final DateTime? scheduledAt;
  final DateTime? startedAt;
  final DateTime? completedAt;

  const SpecialSessionRequestModel({
    required this.id,
    required this.familyId,
    required this.familyName,
    required this.mentorId,
    required this.discipleId,
    required this.discipleName,
    required this.lessonId,
    required this.week,
    required this.day,
    required this.status,
    required this.requestedAt,
    this.scheduledAt,
    this.startedAt,
    this.completedAt,
  });

  factory SpecialSessionRequestModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data()!;
    return SpecialSessionRequestModel(
      id: document.id,
      familyId: data['familyId'] as String? ?? '',
      familyName: data['familyName'] as String? ?? '',
      mentorId: data['mentorId'] as String? ?? '',
      discipleId: data['discipleId'] as String? ?? '',
      discipleName: data['discipleName'] as String? ?? '',
      lessonId: data['lessonId'] as String? ?? '',
      week: (data['week'] as num?)?.toInt() ?? 1,
      day: (data['day'] as num?)?.toInt() ?? 1,
      status: SpecialSessionStatus.values.firstWhere(
        (status) => status.name == data['status'],
        orElse: () => SpecialSessionStatus.pending,
      ),
      requestedAt: _date(data['requestedAt']) ?? DateTime.now(),
      scheduledAt: _date(data['scheduledAt']),
      startedAt: _date(data['startedAt']),
      completedAt: _date(data['completedAt']),
    );
  }

  static DateTime? _date(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
