import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/lesson_model.dart';

abstract class LessonRepository {
  Stream<List<LessonModel>> watchPublishedLessons();
  Future<LessonModel?> getLesson(String lessonId);
  Future<LessonModel?> getFirstLesson();
}

class LessonRepositoryImpl implements LessonRepository {
  final FirebaseFirestore _firestore;

  LessonRepositoryImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<List<LessonModel>> watchPublishedLessons() {
    return _firestore
        .collection('lessons')
        .where('isPublished', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final lessons =
          snapshot.docs.map((doc) => LessonModel.fromFirestore(doc)).toList();

      lessons.sort((a, b) {
        final weekCompare = a.week.compareTo(b.week);
        if (weekCompare != 0) return weekCompare;
        return a.day.compareTo(b.day);
      });

      return lessons;
    });
  }

  @override
  Future<LessonModel?> getLesson(String lessonId) async {
    final doc = await _firestore.collection('lessons').doc(lessonId).get();
    if (doc.exists) {
      return LessonModel.fromFirestore(doc);
    }
    return null;
  }

  @override
  Future<LessonModel?> getFirstLesson() async {
    final snapshot = await _firestore
        .collection('lessons')
        .where('isPublished', isEqualTo: true)
        .orderBy('week')
        .orderBy('day')
        .limit(1)
        .get();
    if (snapshot.docs.isNotEmpty) {
      return LessonModel.fromFirestore(snapshot.docs.first);
    }
    return null;
  }
}
