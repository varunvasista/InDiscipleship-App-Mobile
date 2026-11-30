import 'package:cloud_firestore/cloud_firestore.dart';

class FamilyActiveLessonModel {
  final String familyId;
  final String mentorId;
  final String lastStartedBy;
  final String lessonId;
  final int week;
  final int day;
  final DateTime startedAt;
  final DateTime updatedAt;
  final DateTime? lessonStartedNotificationSentAt;
  final bool programCompleted;

  FamilyActiveLessonModel({
    required this.familyId,
    required this.mentorId,
    required this.lastStartedBy,
    required this.lessonId,
    required this.week,
    required this.day,
    required this.startedAt,
    required this.updatedAt,
    this.lessonStartedNotificationSentAt,
    this.programCompleted = false,
  });

  factory FamilyActiveLessonModel.fromMap(Map<String, dynamic> map) {
    return FamilyActiveLessonModel(
      familyId: map['familyId'] as String? ?? '',
      mentorId: map['mentorId'] as String? ?? '',
      lastStartedBy: map['lastStartedBy'] as String? ?? '',
      lessonId: map['lessonId'] as String? ?? '',
      week: map['week'] as int? ?? 1,
      day: map['day'] as int? ?? 1,
      startedAt: map['startedAt'] != null
          ? (map['startedAt'] as dynamic).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as dynamic).toDate()
          : DateTime.now(),
      lessonStartedNotificationSentAt:
          map['lessonStartedNotificationSentAt'] != null
              ? (map['lessonStartedNotificationSentAt'] as dynamic).toDate()
              : null,
      programCompleted: map['programCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'familyId': familyId,
      'mentorId': mentorId,
      'lastStartedBy': lastStartedBy,
      'lessonId': lessonId,
      'week': week,
      'day': day,
      'startedAt': Timestamp.fromDate(startedAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'lessonStartedNotificationSentAt': lessonStartedNotificationSentAt != null
          ? Timestamp.fromDate(lessonStartedNotificationSentAt!)
          : null,
      'programCompleted': programCompleted,
    };
  }
}
