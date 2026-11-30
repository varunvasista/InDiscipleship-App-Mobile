import 'package:cloud_firestore/cloud_firestore.dart';

class UserProgress {
  final String uid;
  final int currentWeek;
  final int currentDay;
  final String currentLessonId;
  final int completedLessons;
  final int totalLessonsCompleted;
  final num programProgress;
  final DateTime startedAt;
  final DateTime updatedAt;

  UserProgress({
    required this.uid,
    required this.currentWeek,
    required this.currentDay,
    required this.currentLessonId,
    required this.completedLessons,
    required this.totalLessonsCompleted,
    required this.programProgress,
    required this.startedAt,
    required this.updatedAt,
  });

  factory UserProgress.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProgress(
      uid: data['uid'] ?? doc.id,
      currentWeek: data['currentWeek'] ?? 1,
      currentDay: data['currentDay'] ?? 1,
      currentLessonId: data['currentLessonId'] ?? '',
      completedLessons: data['completedLessons'] ?? 0,
      totalLessonsCompleted: data['totalLessonsCompleted'] ?? 0,
      programProgress: data['programProgress'] ?? 0,
      startedAt: (data['startedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'currentWeek': currentWeek,
      'currentDay': currentDay,
      'currentLessonId': currentLessonId,
      'completedLessons': completedLessons,
      'totalLessonsCompleted': totalLessonsCompleted,
      'programProgress': programProgress,
      'startedAt': Timestamp.fromDate(startedAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
