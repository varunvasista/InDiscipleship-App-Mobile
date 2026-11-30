import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/features/user_progress/data/repositories/user_progress_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late UserProgressRepositoryImpl repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = UserProgressRepositoryImpl(firestore: firestore);
  });

  test('special completion updates only the selected disciple and lesson',
      () async {
    const familyId = 'family-1';
    const lessonId = 'week01_day01';
    const mentorId = 'mentor-1';
    const absentDiscipleId = 'disciple-absent';
    const presentDiscipleId = 'disciple-present';
    final attendanceId = '${familyId}_${lessonId}_week01_day01';

    await firestore.collection('users').doc(mentorId).set({'role': 'mentor'});
    for (final discipleId in [absentDiscipleId, presentDiscipleId]) {
      await firestore.collection('users').doc(discipleId).set({
        'role': 'disciple',
        'mentorConnected': true,
        'elijahFamilyId': familyId,
        'currentWeek': 1,
        'currentDay': 1,
      });
      await firestore.collection('user_progress').doc(discipleId).set({
        'uid': discipleId,
        'journeyType': 'with_mentor',
        'currentWeek': 1,
        'currentDay': 1,
        'currentLessonId': lessonId,
        'completedLessons': 0,
        'completedWeeks': 0,
        'completionPercentage': 0.0,
        'programCompleted': false,
      });
    }

    await firestore.collection('attendance').doc(attendanceId).set({
      'familyId': familyId,
      'lessonId': lessonId,
      'week': 1,
      'day': 1,
      'lessonCompleted': false,
      'records': {
        absentDiscipleId: {'status': 'absent'},
        presentDiscipleId: {'status': 'present'},
      },
    });
    await firestore.collection('family_active_lessons').doc(familyId).set({
      'familyId': familyId,
      'lessonId': 'week03_day02',
      'week': 3,
      'day': 2,
    });

    await repository.completeMentorLedLesson(
      familyId: familyId,
      mentorUid: mentorId,
      lessonId: lessonId,
      week: 1,
      day: 1,
      targetDiscipleId: absentDiscipleId,
    );

    final completedProgress = await firestore
        .collection('user_progress')
        .doc(absentDiscipleId)
        .collection('lesson_progress')
        .doc(lessonId)
        .get();
    final untouchedProgress = await firestore
        .collection('user_progress')
        .doc(presentDiscipleId)
        .collection('lesson_progress')
        .doc(lessonId)
        .get();
    final attendance =
        await firestore.collection('attendance').doc(attendanceId).get();
    final activeLesson =
        await firestore.collection('family_active_lessons').doc(familyId).get();

    expect(completedProgress.data()?['completed'], isTrue);
    expect(untouchedProgress.exists, isFalse);
    final untouchedSummary = await firestore
        .collection('user_progress')
        .doc(presentDiscipleId)
        .get();
    expect(untouchedSummary.data()?['completedLessons'], 0);
    expect(attendance.data()?['lessonCompleted'], isFalse);
    expect(activeLesson.data()?['lessonId'], 'week03_day02');
  });

  test('catch-up completion does not move an advanced disciple backwards',
      () async {
    const familyId = 'family-2';
    const lessonId = 'week01_day01';
    const mentorId = 'mentor-2';
    const discipleId = 'disciple-2';
    final attendanceId = '${familyId}_${lessonId}_week01_day01';

    await firestore.collection('users').doc(mentorId).set({'role': 'mentor'});
    await firestore.collection('users').doc(discipleId).set({
      'role': 'disciple',
      'mentorConnected': true,
      'elijahFamilyId': familyId,
      'currentWeek': 2,
      'currentDay': 3,
    });
    await firestore.collection('user_progress').doc(discipleId).set({
      'uid': discipleId,
      'journeyType': 'with_mentor',
      'currentWeek': 2,
      'currentDay': 3,
      'currentLessonId': 'week02_day03',
      'completedLessons': 8,
      'completedWeeks': 1,
      'completionPercentage': 8 / 60,
      'programCompleted': false,
    });
    await firestore.collection('attendance').doc(attendanceId).set({
      'familyId': familyId,
      'lessonId': lessonId,
      'week': 1,
      'day': 1,
      'records': {
        discipleId: {'status': 'absent'},
      },
    });

    await repository.completeMentorLedLesson(
      familyId: familyId,
      mentorUid: mentorId,
      lessonId: lessonId,
      week: 1,
      day: 1,
      targetDiscipleId: discipleId,
    );

    final progress =
        await firestore.collection('user_progress').doc(discipleId).get();
    expect(progress.data()?['currentWeek'], 2);
    expect(progress.data()?['currentDay'], 3);
    expect(progress.data()?['completedLessons'], 8);
    final catchUpLesson = await firestore
        .collection('user_progress')
        .doc(discipleId)
        .collection('lesson_progress')
        .doc(lessonId)
        .get();
    expect(catchUpLesson.data()?['completed'], isTrue);
  });

  test('catch-up completion skips lessons already completed at current pointer',
      () async {
    const familyId = 'family-3';
    const lessonId = 'week01_day01';
    const mentorId = 'mentor-3';
    const discipleId = 'disciple-3';
    final attendanceId = '${familyId}_${lessonId}_week01_day01';

    await firestore.collection('users').doc(mentorId).set({'role': 'mentor'});
    await firestore.collection('users').doc(discipleId).set({
      'role': 'disciple',
      'mentorConnected': true,
      'elijahFamilyId': familyId,
      'currentWeek': 2,
      'currentDay': 3,
    });
    await firestore.collection('user_progress').doc(discipleId).set({
      'uid': discipleId,
      'journeyType': 'with_mentor',
      'currentWeek': 2,
      'currentDay': 3,
      'currentLessonId': 'week02_day03',
      'completedLessons': 8,
      'completedWeeks': 1,
      'completionPercentage': 8 / 60,
      'programCompleted': false,
    });
    for (final completedLessonId in [
      'week02_day03',
      'week02_day04',
    ]) {
      await firestore
          .collection('user_progress')
          .doc(discipleId)
          .collection('lesson_progress')
          .doc(completedLessonId)
          .set({'completed': true});
    }
    await firestore.collection('attendance').doc(attendanceId).set({
      'familyId': familyId,
      'lessonId': lessonId,
      'week': 1,
      'day': 1,
      'records': {
        discipleId: {'status': 'absent'},
      },
    });

    await repository.completeMentorLedLesson(
      familyId: familyId,
      mentorUid: mentorId,
      lessonId: lessonId,
      week: 1,
      day: 1,
      targetDiscipleId: discipleId,
    );

    final progress =
        await firestore.collection('user_progress').doc(discipleId).get();
    expect(progress.data()?['currentWeek'], 2);
    expect(progress.data()?['currentDay'], 5);
    expect(progress.data()?['currentLessonId'], 'week02_day05');
    expect(progress.data()?['completedLessons'], 8);

    final userProfile =
        await firestore.collection('users').doc(discipleId).get();
    expect(userProfile.data()?['currentWeek'], 2);
    expect(userProfile.data()?['currentDay'], 5);
  });

  test(
      'catch-up completion preserves family active lesson when student pointer lags',
      () async {
    const familyId = 'family-4';
    const lessonId = 'week01_day01';
    const mentorId = 'mentor-4';
    const discipleId = 'disciple-4';
    final attendanceId = '${familyId}_${lessonId}_week01_day01';

    await firestore.collection('users').doc(mentorId).set({'role': 'mentor'});
    await firestore.collection('users').doc(discipleId).set({
      'role': 'disciple',
      'mentorConnected': true,
      'elijahFamilyId': familyId,
      'currentWeek': 1,
      'currentDay': 3,
    });
    await firestore.collection('user_progress').doc(discipleId).set({
      'uid': discipleId,
      'journeyType': 'with_mentor',
      'currentWeek': 1,
      'currentDay': 3,
      'currentLessonId': 'week01_day03',
      'completedLessons': 2,
      'completedWeeks': 0,
      'completionPercentage': 2 / 60,
      'programCompleted': false,
    });
    await firestore
        .collection('user_progress')
        .doc(discipleId)
        .collection('lesson_progress')
        .doc(lessonId)
        .set({'completed': true});
    await firestore.collection('family_active_lessons').doc(familyId).set({
      'familyId': familyId,
      'lessonId': 'week01_day04',
      'week': 1,
      'day': 4,
    });
    await firestore.collection('attendance').doc(attendanceId).set({
      'familyId': familyId,
      'lessonId': lessonId,
      'week': 1,
      'day': 1,
      'records': {
        discipleId: {'status': 'absent'},
      },
    });

    await repository.completeMentorLedLesson(
      familyId: familyId,
      mentorUid: mentorId,
      lessonId: lessonId,
      week: 1,
      day: 1,
      targetDiscipleId: discipleId,
    );

    final progress =
        await firestore.collection('user_progress').doc(discipleId).get();
    expect(progress.data()?['currentWeek'], 1);
    expect(progress.data()?['currentDay'], 4);
    expect(progress.data()?['currentLessonId'], 'week01_day04');
    expect(progress.data()?['completedLessons'], 2);

    final userProfile =
        await firestore.collection('users').doc(discipleId).get();
    expect(userProfile.data()?['currentWeek'], 1);
    expect(userProfile.data()?['currentDay'], 4);
  });

  test('special-session completion syncs a lagging pointer to family lesson',
      () async {
    const familyId = 'family-sync';
    const discipleId = 'disciple-sync';
    const catchUpLessonId = 'week01_day01';

    await firestore.collection('users').doc(discipleId).set({
      'firebaseUid': 'firebase-$discipleId',
      'currentWeek': 1,
      'currentDay': 3,
    });
    await firestore.collection('user_progress').doc(discipleId).set({
      'uid': discipleId,
      'journeyType': 'with_mentor',
      'currentWeek': 1,
      'currentDay': 3,
      'currentLessonId': 'week01_day03',
      'completedLessons': 3,
      'completedWeeks': 0,
      'completionPercentage': 3 / 60,
      'programCompleted': false,
    });
    await firestore
        .collection('user_progress')
        .doc(discipleId)
        .collection('lesson_progress')
        .doc(catchUpLessonId)
        .set({'completed': true});
    await firestore
        .collection('user_progress')
        .doc(discipleId)
        .collection('lesson_progress')
        .doc('week01_day03')
        .set({'completed': true});
    await firestore.collection('family_active_lessons').doc(familyId).set({
      'familyId': familyId,
      'lessonId': 'week01_day04',
      'week': 1,
      'day': 4,
    });

    await repository.syncDiscipleToFamilyActiveLesson(
      familyId: familyId,
      discipleId: discipleId,
      completedLessonId: catchUpLessonId,
    );

    final progress =
        await firestore.collection('user_progress').doc(discipleId).get();
    expect(progress.data()?['currentWeek'], 1);
    expect(progress.data()?['currentDay'], 4);
    expect(progress.data()?['currentLessonId'], 'week01_day04');
    expect(progress.data()?['completedLessons'], 3);

    final userProfile =
        await firestore.collection('users').doc(discipleId).get();
    expect(userProfile.data()?['currentWeek'], 1);
    expect(userProfile.data()?['currentDay'], 4);
  });

  test('level reconciliation advances to the next incomplete family lesson',
      () async {
    const familyId = 'family-level-sync';
    const discipleId = 'disciple-level-sync';

    await firestore.collection('users').doc(discipleId).set({
      'firebaseUid': 'firebase-$discipleId',
      'currentWeek': 1,
      'currentDay': 3,
      'elijahFamilyId': familyId,
    });
    await firestore.collection('user_progress').doc(discipleId).set({
      'uid': discipleId,
      'journeyType': 'with_mentor',
      'currentWeek': 1,
      'currentDay': 3,
      'currentLessonId': 'week01_day03',
      'completedLessons': 3,
      'completedWeeks': 0,
      'completionPercentage': 3 / 60,
      'programCompleted': false,
    });
    await firestore
        .collection('user_progress')
        .doc(discipleId)
        .collection('lesson_progress')
        .doc('week01_day03')
        .set({'completed': true});
    await firestore.collection('family_active_lessons').doc(familyId).set({
      'familyId': familyId,
      'lessonId': 'week01_day04',
      'week': 1,
      'day': 4,
    });

    await repository.reconcileProgressToNextIncompleteLesson(
      familyId: familyId,
      discipleId: discipleId,
    );

    final progress =
        await firestore.collection('user_progress').doc(discipleId).get();
    expect(progress.data()?['currentWeek'], 1);
    expect(progress.data()?['currentDay'], 4);
    expect(progress.data()?['currentLessonId'], 'week01_day04');
    expect(progress.data()?['completedLessons'], 3);
  });

  test('level reconciliation restores a present lesson from family attendance',
      () async {
    const familyId = 'family-attendance-progress';
    const discipleId = 'disciple-attendance-progress';
    const lessonId = 'week01_day01';

    await firestore.collection('users').doc(discipleId).set({
      'firebaseUid': 'firebase-$discipleId',
      'elijahFamilyId': familyId,
    });
    await firestore.collection('user_progress').doc(discipleId).set({
      'uid': discipleId,
      'journeyType': 'with_mentor',
      'currentWeek': 1,
      'currentDay': 1,
      'currentLessonId': lessonId,
      'completedLessons': 0,
      'completedWeeks': 0,
      'programCompleted': true,
    });
    await firestore.collection('family_active_lessons').doc(familyId).set({
      'familyId': familyId,
      'lessonId': 'week12_day05',
      'week': 12,
      'day': 5,
      'programCompleted': true,
    });
    await firestore
        .collection('attendance')
        .doc('${familyId}_${lessonId}_week01_day01')
        .set({
      'familyId': familyId,
      'discipleFirebaseUids': ['firebase-$discipleId'],
      'lessonId': lessonId,
      'week': 1,
      'day': 1,
      'status': 'completed',
      'lessonCompleted': true,
      'records': {
        discipleId: {'status': 'present'},
      },
    });

    await repository.reconcileProgressToNextIncompleteLesson(
      familyId: familyId,
      discipleId: discipleId,
    );

    final progress =
        await firestore.collection('user_progress').doc(discipleId).get();
    final restoredLesson = await firestore
        .collection('user_progress')
        .doc(discipleId)
        .collection('lesson_progress')
        .doc(lessonId)
        .get();
    expect(progress.data()?['currentWeek'], 1);
    expect(progress.data()?['currentDay'], 2);
    expect(progress.data()?['currentLessonId'], 'week01_day02');
    expect(progress.data()?['completedLessons'], 1);
    expect(restoredLesson.data()?['completed'], isTrue);
    expect(restoredLesson.data()?['completionSource'], 'mentor_attendance');
  });

  test('level reconciliation ignores attendance not scoped to the student',
      () async {
    const familyId = 'family-unreadable-attendance';
    const discipleId = 'disciple-unreadable-attendance';
    const lessonId = 'week01_day01';

    await firestore.collection('users').doc(discipleId).set({
      'firebaseUid': 'firebase-$discipleId',
      'elijahFamilyId': familyId,
    });
    await firestore.collection('user_progress').doc(discipleId).set({
      'uid': discipleId,
      'journeyType': 'with_mentor',
      'currentWeek': 1,
      'currentDay': 1,
      'currentLessonId': lessonId,
      'completedLessons': 0,
      'completedWeeks': 0,
      'programCompleted': false,
    });
    await firestore.collection('family_active_lessons').doc(familyId).set({
      'familyId': familyId,
      'lessonId': 'week01_day02',
      'week': 1,
      'day': 2,
    });
    await firestore
        .collection('attendance')
        .doc('${familyId}_${lessonId}_week01_day01')
        .set({
      'familyId': familyId,
      'lessonId': lessonId,
      'week': 1,
      'day': 1,
      'lessonCompleted': true,
      'records': {
        discipleId: {'status': 'present'},
      },
    });

    await repository.reconcileProgressToNextIncompleteLesson(
      familyId: familyId,
      discipleId: discipleId,
    );

    final progress =
        await firestore.collection('user_progress').doc(discipleId).get();
    final lessonProgress = await firestore
        .collection('user_progress')
        .doc(discipleId)
        .collection('lesson_progress')
        .doc(lessonId)
        .get();
    expect(progress.data()?['currentLessonId'], lessonId);
    expect(lessonProgress.exists, isFalse);
  });

  test('attendance reconciliation does not skip an absent chapter', () async {
    const familyId = 'family-attendance-absent';
    const discipleId = 'disciple-attendance-absent';

    await firestore.collection('users').doc(discipleId).set({
      'firebaseUid': 'firebase-$discipleId',
      'elijahFamilyId': familyId,
    });
    await firestore.collection('user_progress').doc(discipleId).set({
      'uid': discipleId,
      'journeyType': 'with_mentor',
      'currentWeek': 12,
      'currentDay': 5,
      'currentLessonId': 'week12_day05',
      'completedLessons': 59,
      'programCompleted': true,
    });
    await firestore.collection('family_active_lessons').doc(familyId).set({
      'familyId': familyId,
      'lessonId': 'week12_day05',
      'week': 12,
      'day': 5,
      'programCompleted': true,
    });
    for (final entry in [
      ('week01_day01', 1, 1, 'absent'),
      ('week01_day02', 1, 2, 'present'),
    ]) {
      await firestore
          .collection('attendance')
          .doc(
              '${familyId}_${entry.$1}_week${entry.$2.toString().padLeft(2, '0')}_day${entry.$3.toString().padLeft(2, '0')}')
          .set({
        'familyId': familyId,
        'discipleFirebaseUids': ['firebase-$discipleId'],
        'lessonId': entry.$1,
        'week': entry.$2,
        'day': entry.$3,
        'status': 'completed',
        'lessonCompleted': true,
        'records': {
          discipleId: {'status': entry.$4},
        },
      });
    }

    await repository.reconcileProgressToNextIncompleteLesson(
      familyId: familyId,
      discipleId: discipleId,
    );

    final progress =
        await firestore.collection('user_progress').doc(discipleId).get();
    expect(progress.data()?['currentWeek'], 1);
    expect(progress.data()?['currentDay'], 1);
    expect(progress.data()?['currentLessonId'], 'week01_day01');
    expect(
      await firestore
          .collection('user_progress')
          .doc(discipleId)
          .collection('lesson_progress')
          .doc('week01_day02')
          .get()
          .then((doc) => doc.data()?['completed']),
      isTrue,
    );
  });

  test('level reconciliation does not skip an incomplete lesson', () async {
    const familyId = 'family-no-skip';
    const discipleId = 'disciple-no-skip';

    await firestore.collection('users').doc(discipleId).set({
      'firebaseUid': 'firebase-$discipleId',
      'currentWeek': 1,
      'currentDay': 3,
      'elijahFamilyId': familyId,
    });
    await firestore.collection('user_progress').doc(discipleId).set({
      'uid': discipleId,
      'journeyType': 'with_mentor',
      'currentWeek': 1,
      'currentDay': 3,
      'currentLessonId': 'week01_day03',
      'completedLessons': 2,
      'completedWeeks': 0,
      'completionPercentage': 2 / 60,
      'programCompleted': false,
    });
    await firestore.collection('family_active_lessons').doc(familyId).set({
      'familyId': familyId,
      'lessonId': 'week01_day04',
      'week': 1,
      'day': 4,
    });

    await repository.reconcileProgressToNextIncompleteLesson(
      familyId: familyId,
      discipleId: discipleId,
    );

    final progress =
        await firestore.collection('user_progress').doc(discipleId).get();
    expect(progress.data()?['currentDay'], 3);
    expect(progress.data()?['currentLessonId'], 'week01_day03');
  });

  test('level reconciliation sends a student back to their first absent lesson',
      () async {
    const familyId = 'family-catch-up';
    const discipleId = 'disciple-catch-up';
    const missingLessonId = 'week03_day02';

    await firestore.collection('users').doc(discipleId).set({
      'firebaseUid': 'firebase-$discipleId',
      'elijahFamilyId': familyId,
    });
    await firestore.collection('user_progress').doc(discipleId).set({
      'uid': discipleId,
      'journeyType': 'with_mentor',
      'currentWeek': 12,
      'currentDay': 5,
      'currentLessonId': 'week12_day05',
      'completedLessons': 59,
      'completedWeeks': 11,
      'programCompleted': false,
    });
    await firestore.collection('family_active_lessons').doc(familyId).set({
      'familyId': familyId,
      'lessonId': 'week12_day05',
      'week': 12,
      'day': 5,
      'programCompleted': true,
    });
    for (var index = 1; index <= 60; index++) {
      final week = ((index - 1) ~/ 5) + 1;
      final day = ((index - 1) % 5) + 1;
      final lessonId =
          'week${week.toString().padLeft(2, '0')}_day${day.toString().padLeft(2, '0')}';
      if (lessonId == missingLessonId) continue;
      await firestore
          .collection('user_progress')
          .doc(discipleId)
          .collection('lesson_progress')
          .doc(lessonId)
          .set({'completed': true});
    }

    await repository.reconcileProgressToNextIncompleteLesson(
      familyId: familyId,
      discipleId: discipleId,
    );

    final progress =
        await firestore.collection('user_progress').doc(discipleId).get();
    expect(progress.data()?['currentWeek'], 3);
    expect(progress.data()?['currentDay'], 2);
    expect(progress.data()?['currentLessonId'], missingLessonId);
    expect(progress.data()?['programCompleted'], isFalse);
  });

  test('level reconciliation marks a student complete after all 60 lessons',
      () async {
    const familyId = 'family-all-complete';
    const discipleId = 'disciple-all-complete';

    await firestore.collection('users').doc(discipleId).set({
      'firebaseUid': 'firebase-$discipleId',
      'elijahFamilyId': familyId,
    });
    await firestore.collection('user_progress').doc(discipleId).set({
      'uid': discipleId,
      'journeyType': 'with_mentor',
      'currentWeek': 12,
      'currentDay': 5,
      'currentLessonId': 'week12_day05',
      'completedLessons': 59,
      'completedWeeks': 11,
      'programCompleted': false,
    });
    await firestore.collection('family_active_lessons').doc(familyId).set({
      'familyId': familyId,
      'lessonId': 'week12_day05',
      'week': 12,
      'day': 5,
      'programCompleted': true,
    });
    for (var index = 1; index <= 60; index++) {
      final week = ((index - 1) ~/ 5) + 1;
      final day = ((index - 1) % 5) + 1;
      final lessonId =
          'week${week.toString().padLeft(2, '0')}_day${day.toString().padLeft(2, '0')}';
      await firestore
          .collection('user_progress')
          .doc(discipleId)
          .collection('lesson_progress')
          .doc(lessonId)
          .set({'completed': true});
    }

    await repository.reconcileProgressToNextIncompleteLesson(
      familyId: familyId,
      discipleId: discipleId,
    );

    final progress =
        await firestore.collection('user_progress').doc(discipleId).get();
    expect(progress.data()?['programCompleted'], isTrue);
    expect(progress.data()?['completedLessons'], 60);
    expect(progress.data()?['completedWeeks'], 12);
  });

  test('archives the family when all disciples complete the final lesson',
      () async {
    const familyId = 'family-final';
    const lessonId = 'week12_day05';
    const mentorId = 'mentor-final';
    const absentDiscipleId = 'disciple-final-absent';
    const completedDiscipleId = 'disciple-final-complete';
    final attendanceId = '${familyId}_${lessonId}_week12_day05';

    await firestore.collection('users').doc(mentorId).set({'role': 'mentor'});
    await firestore.collection('users').doc(absentDiscipleId).set({
      'role': 'disciple',
      'mentorConnected': true,
      'elijahFamilyId': familyId,
    });
    await firestore.collection('user_progress').doc(absentDiscipleId).set({
      'uid': absentDiscipleId,
      'journeyType': 'with_mentor',
      'currentWeek': 12,
      'currentDay': 5,
      'currentLessonId': lessonId,
      'completedLessons': 59,
      'completedWeeks': 11,
      'completionPercentage': 59 / 60,
      'programCompleted': false,
    });
    await firestore
        .collection('user_progress')
        .doc(completedDiscipleId)
        .collection('lesson_progress')
        .doc(lessonId)
        .set({'completed': true});
    await firestore.collection('family_active_lessons').doc(familyId).set({
      'familyId': familyId,
      'lessonId': lessonId,
      'week': 12,
      'day': 5,
    });
    await firestore.collection('attendance').doc(attendanceId).set({
      'familyId': familyId,
      'lessonId': lessonId,
      'week': 12,
      'day': 5,
      'records': {
        absentDiscipleId: {'status': 'absent'},
        completedDiscipleId: {'status': 'absent'},
      },
    });

    await repository.completeMentorLedLesson(
      familyId: familyId,
      mentorUid: mentorId,
      lessonId: lessonId,
      week: 12,
      day: 5,
      targetDiscipleId: absentDiscipleId,
    );

    expect(
      (await firestore.collection('elijah_families').doc(familyId).get())
          .data()?['isArchived'],
      isTrue,
    );
    expect(
      (await firestore.collection('family_chats').doc(familyId).get())
          .data()?['isArchived'],
      isTrue,
    );
    expect(
      (await firestore.collection('family_active_lessons').doc(familyId).get())
          .data()?['programCompleted'],
      isTrue,
    );
  });

  test('backfills missing attendance and promotes only with all present',
      () async {
    const familyId = 'family-promotion-backfill';
    const lessonId = 'week12_day05';
    const mentorId = 'mentor-promotion-backfill';
    const discipleId = 'disciple-promotion-backfill';
    final attendanceId = '${familyId}_${lessonId}_week12_day05';

    await firestore.collection('users').doc(mentorId).set({'role': 'mentor'});
    await firestore.collection('users').doc(discipleId).set({
      'role': 'disciple',
      'mentorConnected': true,
      'elijahFamilyId': familyId,
    });
    await firestore.collection('user_progress').doc(discipleId).set({
      'uid': discipleId,
      'journeyType': 'with_mentor',
      'currentWeek': 12,
      'currentDay': 5,
      'currentLessonId': lessonId,
      'completedLessons': 59,
      'completedWeeks': 11,
      'programCompleted': false,
    });
    await firestore.collection('family_active_lessons').doc(familyId).set({
      'familyId': familyId,
      'lessonId': lessonId,
      'week': 12,
      'day': 5,
    });
    await firestore.collection('attendance').doc(attendanceId).set({
      'familyId': familyId,
      'lessonId': lessonId,
      'week': 12,
      'day': 5,
      'records': {
        discipleId: {'status': 'present'},
      },
    });

    await repository.completeMentorLedLesson(
      familyId: familyId,
      mentorUid: mentorId,
      lessonId: lessonId,
      week: 12,
      day: 5,
    );

    final user = await firestore.collection('users').doc(discipleId).get();
    final firstDayAttendance = await firestore
        .collection('attendance')
        .doc('${familyId}_week01_day01_week01_day01')
        .get();
    expect(user.data()?['role'], 'mentor');
    expect(
      firstDayAttendance.data()?['records'][discipleId]['status'],
      'present',
    );
    expect(
      firstDayAttendance.data()?['records'][discipleId]
          ['backfilledMissingAttendance'],
      isTrue,
    );
  });

  test('preserves explicit absences and blocks mentor promotion', () async {
    const familyId = 'family-promotion-absent';
    const lessonId = 'week12_day05';
    const mentorId = 'mentor-promotion-absent';
    const discipleId = 'disciple-promotion-absent';
    final attendanceId = '${familyId}_${lessonId}_week12_day05';
    final absentAttendanceId = '${familyId}_week01_day01_week01_day01';

    await firestore.collection('users').doc(mentorId).set({'role': 'mentor'});
    await firestore.collection('users').doc(discipleId).set({
      'role': 'disciple',
      'mentorConnected': true,
      'elijahFamilyId': familyId,
    });
    await firestore.collection('user_progress').doc(discipleId).set({
      'uid': discipleId,
      'journeyType': 'with_mentor',
      'currentWeek': 12,
      'currentDay': 5,
      'currentLessonId': lessonId,
      'completedLessons': 59,
      'completedWeeks': 11,
      'programCompleted': false,
    });
    await firestore.collection('family_active_lessons').doc(familyId).set({
      'familyId': familyId,
      'lessonId': lessonId,
      'week': 12,
      'day': 5,
    });
    await firestore.collection('attendance').doc(absentAttendanceId).set({
      'familyId': familyId,
      'lessonId': 'week01_day01',
      'week': 1,
      'day': 1,
      'records': {
        discipleId: {'status': 'absent'},
      },
    });
    await firestore.collection('attendance').doc(attendanceId).set({
      'familyId': familyId,
      'lessonId': lessonId,
      'week': 12,
      'day': 5,
      'records': {
        discipleId: {'status': 'present'},
      },
    });

    await repository.completeMentorLedLesson(
      familyId: familyId,
      mentorUid: mentorId,
      lessonId: lessonId,
      week: 12,
      day: 5,
    );

    final user = await firestore.collection('users').doc(discipleId).get();
    final absentAttendance =
        await firestore.collection('attendance').doc(absentAttendanceId).get();
    final missingAttendance = await firestore
        .collection('attendance')
        .doc('${familyId}_week01_day02_week01_day02')
        .get();
    expect(user.data()?['role'], isNot('mentor'));
    expect(user.data()?['userType'], isNot('mentor'));
    expect(absentAttendance.data()?['records'][discipleId]['status'], 'absent');
    expect(
        missingAttendance.data()?['records'][discipleId]['status'], 'present');
  });

  test('promotes after the last recorded absence is corrected to present',
      () async {
    const familyId = 'family-promotion-correction';
    const mentorId = 'mentor-promotion-correction';
    const discipleId = 'disciple-promotion-correction';
    const lessonId = 'week01_day01';
    const attendanceId = '${familyId}_${lessonId}_week01_day01';
    final attendanceRef = firestore.collection('attendance').doc(attendanceId);

    await firestore.collection('users').doc(mentorId).set({'role': 'mentor'});
    await firestore.collection('users').doc(discipleId).set({
      'role': 'disciple',
      'mentorConnected': true,
      'elijahFamilyId': familyId,
    });
    await firestore.collection('user_progress').doc(discipleId).set({
      'uid': discipleId,
      'journeyType': 'with_mentor',
      'currentWeek': 12,
      'currentDay': 5,
      'currentLessonId': 'week12_day05',
      'completedLessons': 60,
      'completedWeeks': 12,
      'programCompleted': true,
    });
    await attendanceRef.set({
      'familyId': familyId,
      'lessonId': lessonId,
      'week': 1,
      'day': 1,
      'status': 'completed',
      'lessonCompleted': true,
      'records': {
        discipleId: {'status': 'absent'},
      },
    });

    await firestore.runTransaction((transaction) async {
      await transaction.get(attendanceRef);
      await repository.completeCorrectedAttendance(
        transaction,
        familyId,
        lessonId,
        1,
        1,
        [discipleId],
        mentorId,
        attendanceId,
      );
      transaction.update(
        attendanceRef,
        {'records.$discipleId.status': 'present'},
      );
    });

    final user = await firestore.collection('users').doc(discipleId).get();
    final correctedAttendance = await attendanceRef.get();
    expect(user.data()?['role'], 'mentor');
    expect(correctedAttendance.data()?['records'][discipleId]['status'],
        'present');
  });
}
