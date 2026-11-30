import 'package:cloud_firestore/cloud_firestore.dart';

class LessonCompletion {
  final String id;
  final String uid;
  final int week;
  final int day;
  final String lessonId;
  final DateTime completedAt;

  LessonCompletion({
    required this.id,
    required this.uid,
    required this.week,
    required this.day,
    required this.lessonId,
    required this.completedAt,
  });

  factory LessonCompletion.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LessonCompletion(
      id: doc.id,
      uid: data['uid'] ?? '',
      week: data['week'] ?? 1,
      day: data['day'] ?? 1,
      lessonId: data['lessonId'] ?? '',
      completedAt:
          (data['completedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'week': week,
      'day': day,
      'lessonId': lessonId,
      'completedAt': Timestamp.fromDate(completedAt),
    };
  }
}
