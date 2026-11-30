import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:indiscipleship/features/user_progress/data/repositories/user_progress_repository.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late UserProgressRepositoryImpl repository;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    repository = UserProgressRepositoryImpl(firestore: fakeFirestore);
  });

  group('Response Saving', () {
    test('Self-paced disciple: Auto-save works and persists', () async {
      final uid = 'disciple1';
      final lessonId = 'week01_day01';
      final journeyType = 'without_mentor';

      await repository.saveLessonResponseDraft(
        uid: uid,
        lessonId: lessonId,
        journeyType: journeyType,
        connectAnswers: ['Hello World'],
      );

      final path = 'user_progress/$uid/lesson_progress/$lessonId';
      final doc = await fakeFirestore.doc(path).get();

      expect(doc.exists, true);
      final data = doc.data() as Map<String, dynamic>;
      expect(data['connectAnswers'], ['Hello World']);
    });

    test(
        'Mentor-controlled disciple: Responses persist after mentor completion',
        () async {
      final uid = 'disciple2';
      final mentorUid = 'mentor1';
      final familyId = 'family1';
      final lessonId = 'week01_day01';
      final week = 1;
      final day = 1;

      await fakeFirestore.collection('users').doc(uid).set({
        'mentorConnected': true,
        'elijahFamilyId': familyId,
        'journeyType': 'with_mentor'
      });
      await fakeFirestore
          .collection('users')
          .doc(mentorUid)
          .set({'role': 'mentor'});
      await fakeFirestore
          .collection('elijah_families')
          .doc(familyId)
          .set({'mentorId': mentorUid});

      final padW = week.toString().padLeft(2, '0');
      final padD = day.toString().padLeft(2, '0');
      final attendanceDocId = '${familyId}_${lessonId}_week${padW}_day$padD';
      await fakeFirestore.collection('attendance').doc(attendanceDocId).set({
        'status': 'pending',
        'records': {
          uid: {'status': 'present'}
        }
      });

      await fakeFirestore
          .collection('family_active_lessons')
          .doc(familyId)
          .set({
        'lessonId': lessonId,
        'week': week,
        'day': day,
      });

      await repository.saveLessonResponseDraft(
        uid: uid,
        lessonId: lessonId,
        journeyType: 'with_mentor',
        discoverAnswers: ['Initial answer'],
      );

      await repository.completeMentorLedLesson(
        familyId: familyId,
        mentorUid: mentorUid,
        lessonId: lessonId,
        week: week,
        day: day,
      );

      final path = 'user_progress/$uid/lesson_progress/$lessonId';
      final docAfterCompletion = await fakeFirestore.doc(path).get();
      final dataAfterCompletion =
          docAfterCompletion.data() as Map<String, dynamic>;

      expect(dataAfterCompletion['completed'], true);
      expect(dataAfterCompletion['submitted'] ?? false, false);

      await repository.saveLessonResponseDraft(
        uid: uid,
        lessonId: lessonId,
        journeyType: 'with_mentor',
        discoverAnswers: ['Initial answer', 'Updated answer post-attendance'],
      );

      final finalDoc = await fakeFirestore.doc(path).get();
      final finalData = finalDoc.data() as Map<String, dynamic>;
      expect(finalData['discoverAnswers'],
          ['Initial answer', 'Updated answer post-attendance']);
    });
  });
}
