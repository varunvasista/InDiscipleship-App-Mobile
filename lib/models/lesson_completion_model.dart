import 'package:cloud_firestore/cloud_firestore.dart';

class LessonCompletionModel {
  final String id;
  final String uid;
  final int week;
  final int day;
  final String lessonId;
  final DateTime? completedAt;

  LessonCompletionModel({
    required this.id,
    required this.uid,
    required this.week,
    required this.day,
    required this.lessonId,
    this.completedAt,
  });

  factory LessonCompletionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return LessonCompletionModel(
      id: doc.id,
      uid: data['uid'] as String? ?? '',
      week: (data['week'] as num?)?.toInt() ?? 1,
      day: (data['day'] as num?)?.toInt() ?? 1,
      lessonId: data['lessonId'] as String? ?? '',
      completedAt: _parseDateTime(data['completedAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'week': week,
      'day': day,
      'lessonId': lessonId,
      'completedAt': _dateTimeToTimestamp(completedAt),
    };
  }

  LessonCompletionModel copyWith({
    String? id,
    String? uid,
    int? week,
    int? day,
    String? lessonId,
    DateTime? completedAt,
  }) {
    return LessonCompletionModel(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      week: week ?? this.week,
      day: day ?? this.day,
      lessonId: lessonId ?? this.lessonId,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }

  static dynamic _dateTimeToTimestamp(DateTime? dateTime) {
    if (dateTime == null) return null;
    return Timestamp.fromDate(dateTime);
  }
}
