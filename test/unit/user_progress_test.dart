import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';
import 'package:indiscipleship/features/user_progress/data/repositories/user_progress_repository.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;

  late UserProgressRepositoryImpl progressRepo;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();

    progressRepo = UserProgressRepositoryImpl(firestore: fakeFirestore);
  });

  group('UserProgressRepository Tests', () {
    test('first completed lesson starts streak at one, not old app-open count',
        () async {
      const uid = 'first-completion-streak';
      await fakeFirestore.collection('users').doc(uid).set({
        'role': 'disciple',
      });
      await fakeFirestore.collection('user_progress').doc(uid).set({
        'uid': uid,
        'journeyType': 'without_mentor',
        'currentWeek': 1,
        'currentDay': 1,
        'currentLessonId': 'week01_day01',
        'completedLessons': 0,
        'completedWeeks': 0,
        'completionPercentage': 0.0,
        'dayStreak': 2,
        'lastActiveAt': Timestamp.fromDate(DateTime.now()),
        'programCompleted': false,
      });

      for (final stage in [
        LessonStage.checkIn,
        LessonStage.connect,
        LessonStage.discover,
        LessonStage.challenge,
        LessonStage.stillThirsty,
      ]) {
        await progressRepo.completeStage(
          uid: uid,
          lessonId: 'week01_day01',
          stage: stage,
          week: 1,
          day: 1,
          journeyType: 'without_mentor',
        );
      }

      final progress =
          await fakeFirestore.collection('user_progress').doc(uid).get();
      expect(progress.data()?['completedLessons'], 1);
      expect(progress.data()?['dayStreak'], 1);
      expect(progress.data()?['lastCompletedAt'], isNotNull);
    });

    test(
        'completeLesson adds completion record and updates progress atomically without duplicates',
        () async {
      const uid = 'progressuser';

      // Initialize documents using signUp
      await fakeFirestore.collection('users').doc(uid).set({
        'fullName': 'Progress User',
        'username': uid,
        'role': 'disciple',
        'isActive': true,
        'mentorId': '',
        'mentorName': '',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await fakeFirestore.collection('user_progress').doc(uid).set({
        'uid': uid,
        'currentWeek': 1,
        'currentDay': 1,
        'currentLessonId': 'week01_day01',
        'completedLessons': 0,
        'programProgress': 0.0,
        'dayStreak': 0,
        'badgeCount': 0,
        'startedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Complete lesson 1
      await progressRepo.markLessonComplete(
        uid: uid,
        lessonId: 'lesson_w1_d1',
        week: 1,
        day: 1,
        timeSpent: 0,
      );

      // Check completions doc was created
      final completions = await fakeFirestore
          .collection('user_progress')
          .doc(uid)
          .collection('completed_lessons')
          .get();
      expect(completions.docs.length, equals(1));
      expect(completions.docs.first.id, equals('lesson_w1_d1'));

      // Check user progress updated
      final progress = await progressRepo.getCurrentProgress(uid);
      expect(progress, isNotNull);
      expect(progress.completedLessons, equals(1));
      expect(progress.completionPercentage, equals(1 / 60));

      // Attempt duplicate completion of same lesson
      await progressRepo.markLessonComplete(
        uid: uid,
        lessonId: 'lesson_w1_d1',
        week: 1,
        day: 1,
        timeSpent: 0,
      );

      // Verify no duplicate document is created and progress does not increment
      final completionsAfter = await fakeFirestore
          .collection('user_progress')
          .doc(uid)
          .collection('completed_lessons')
          .get();
      expect(completionsAfter.docs.length, equals(1));

      final progressAfter = await progressRepo.getCurrentProgress(uid);
      expect(progressAfter.completedLessons, equals(1));
    });

    test(
        'updateCurrentWeekDay changes currentLessonId, week and day indicators',
        () async {
      const uid = 'indicatoruser';

      await fakeFirestore.collection('users').doc(uid).set({
        'fullName': 'Progress User',
        'username': uid,
        'role': 'disciple',
        'isActive': true,
        'mentorId': '',
        'mentorName': '',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await fakeFirestore.collection('user_progress').doc(uid).set({
        'uid': uid,
        'currentWeek': 1,
        'currentDay': 1,
        'currentLessonId': 'week01_day01',
        'completedLessons': 0,
        'programProgress': 0.0,
        'dayStreak': 0,
        'badgeCount': 0,
        'startedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await progressRepo.updateCurrentWeekDay(
        uid,
        2,
        3,
      );

      final progress = await progressRepo.getCurrentProgress(uid);
      expect(progress, isNotNull);
      expect(progress.currentLessonId, equals('week02_day03'));
      expect(progress.currentWeek, equals(2));
      expect(progress.currentDay, equals(3));
    });

    test(
        'lesson completion advances the student only when the mentor confirms Tomorrow',
        () async {
      const mentorUid = 'mentor_test';
      const discipleUid = 'disciple_test';
      const familyId = 'family_test';

      // 1. Create mentor
      await fakeFirestore.collection('users').doc(mentorUid).set({
        'role': 'mentor',
        'uid': mentorUid,
      });

      // 2. Create disciple
      await fakeFirestore.collection('users').doc(discipleUid).set({
        'role': 'disciple',
        'uid': discipleUid,
        'mentorConnected': true,
        'elijahFamilyId': familyId,
        'currentWeek': 2,
        'currentDay': 3,
      });
      // Disciple progress doc
      await fakeFirestore.collection('user_progress').doc(discipleUid).set({
        'uid': discipleUid,
        'currentWeek': 2,
        'currentDay': 3,
        'currentLessonId': 'week02_day03',
        'completedLessons': 7,
      });

      // 3. Create family documents
      await fakeFirestore.collection('elijah_families').doc(familyId).set({
        'mentorId': mentorUid,
      });
      await fakeFirestore
          .collection('family_active_lessons')
          .doc(familyId)
          .set({
        'lessonId': 'week02_day03',
        'week': 2,
        'day': 3,
      });

      // 4. Attendance is saved before the mentor chooses Tomorrow.
      final attendanceDocId = '${familyId}_week02_day03_week02_day03';
      await fakeFirestore.collection('attendance').doc(attendanceDocId).set({
        'familyId': familyId,
        'lessonId': 'week02_day03',
        'week': 2,
        'day': 3,
        'status': 'completed',
        'records': {
          discipleUid: {
            'status': 'present',
          }
        }
      });

      final beforeTomorrow = await fakeFirestore
          .collection('user_progress')
          .doc(discipleUid)
          .get();
      expect(beforeTomorrow.data()?['currentWeek'], 2);
      expect(beforeTomorrow.data()?['currentDay'], 3);
      expect(beforeTomorrow.data()?['completedLessons'], 7);

      // 5. Mentor chooses Tomorrow, completing and advancing the lesson.
      await progressRepo.completeMentorLedLesson(
        familyId: familyId,
        mentorUid: mentorUid,
        lessonId: 'week02_day03',
        week: 2,
        day: 3,
      );

      // 6. Verify Disciple Progress advanced to week02_day04.
      final progressDoc = await fakeFirestore
          .collection('user_progress')
          .doc(discipleUid)
          .get();
      expect(progressDoc.data()?['completedLessons'], equals(8));
      expect(progressDoc.data()?['currentWeek'], equals(2));
      expect(progressDoc.data()?['currentDay'], equals(4));
      expect(progressDoc.data()?['currentLessonId'], 'week02_day04');

      // 7. The attendance record is complete and lesson completion is distinct.
      final attendanceDoc = await fakeFirestore
          .collection('attendance')
          .doc(attendanceDocId)
          .get();
      expect(attendanceDoc.data()?['status'], equals('completed'));
      expect(attendanceDoc.data()?['lessonCompleted'], isTrue);

      // 8. Verify Family Active Lesson advanced on mentor confirmation.
      final familyActiveDoc = await fakeFirestore
          .collection('family_active_lessons')
          .doc(familyId)
          .get();
      expect(familyActiveDoc.data()?['lessonId'], equals('week02_day04'));

      await progressRepo.completeMentorLedLesson(
        familyId: familyId,
        mentorUid: mentorUid,
        lessonId: 'week02_day03',
        week: 2,
        day: 3,
      );
      final progressAfterRepeat = await fakeFirestore
          .collection('user_progress')
          .doc(discipleUid)
          .get();
      expect(progressAfterRepeat.data()?['completedLessons'], equals(8));
      expect(familyActiveDoc.data()?['week'], equals(2));
      expect(familyActiveDoc.data()?['day'], equals(4));
    });
  });
}
