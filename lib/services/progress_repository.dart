import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_progress.dart';

import '../models/journal.dart';

class ProgressRepository {
  final FirebaseFirestore _firestore;

  ProgressRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // --- Progress & Lesson Completions ---

  /// Atomically complete a lesson:
  /// 1. Checks if already completed to prevent duplicates.
  /// 2. Adds to lesson_completions collection.
  /// 3. Updates user_progress collection.
  Future<void> completeLesson({
    required String uid,
    required int week,
    required int day,
    required String lessonId,
  }) async {
    final progressRef = _firestore.collection('user_progress').doc(uid);
    final completionsRef = _firestore.collection('lesson_completions');

    await _firestore.runTransaction((transaction) async {
      // 1. Check for duplicates
      final existingCompletionQuery = await completionsRef
          .where('uid', isEqualTo: uid)
          .where('lessonId', isEqualTo: lessonId)
          .limit(1)
          .get();

      if (existingCompletionQuery.docs.isNotEmpty) {
        throw Exception('Lesson already completed');
      }

      // 2. Add to lesson_completions
      final newCompletionRef = completionsRef.doc();
      transaction.set(newCompletionRef, {
        'uid': uid,
        'week': week,
        'day': day,
        'lessonId': lessonId,
        'completedAt': FieldValue.serverTimestamp(),
      });

      // 3. Update user_progress
      final progressDoc = await transaction.get(progressRef);
      if (progressDoc.exists) {
        final data = progressDoc.data()!;
        final currentCompleted = data['completedLessons'] as int? ?? 0;
        final totalCompleted = data['totalLessonsCompleted'] as int? ?? 0;

        transaction.update(progressRef, {
          'completedLessons': currentCompleted + 1,
          'totalLessonsCompleted': totalCompleted + 1,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  Future<UserProgress?> getUserProgress(String uid) async {
    final doc = await _firestore.collection('user_progress').doc(uid).get();
    if (doc.exists) {
      return UserProgress.fromFirestore(doc);
    }
    return null;
  }

  // --- Journals ---

  Future<void> addJournalEntry({
    required String uid,
    required int week,
    required int day,
    required String reflection,
  }) async {
    await _firestore.collection('journals').add({
      'uid': uid,
      'week': week,
      'day': day,
      'reflection': reflection,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Journal>> getJournals(String uid) async {
    final snapshot = await _firestore
        .collection('journals')
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => Journal.fromFirestore(doc)).toList();
  }

  // --- Attendance ---

  Future<void> markAttendance({
    required String mentorId,
    required String discipleId,
    required int week,
    required int day,
    required bool present,
  }) async {
    await _firestore.collection('attendance').add({
      'mentorId': mentorId,
      'discipleId': discipleId,
      'week': week,
      'day': day,
      'present': present,
      'markedAt': FieldValue.serverTimestamp(),
    });
  }
}
