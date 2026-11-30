import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/features/mentor/data/repositories/elijah_family_repository.dart';
import 'package:indiscipleship/features/mentor/domain/models/start_lesson_result.dart';

class _NoUserFirebaseAuth implements FirebaseAuth {
  @override
  User? get currentUser => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeFirebaseFirestore firestore;
  late ElijahFamilyRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = ElijahFamilyRepository(
      firestore: firestore,
      auth: _NoUserFirebaseAuth(),
    );
  });

  test('removing a disciple disconnects mentor and resumes without-mentor mode',
      () async {
    final now = DateTime(2026, 1, 1);
    await firestore.collection('elijah_families').doc('family-1').set({
      'familyName': 'North Family',
      'mentorId': 'mentor-1',
      'memberCount': 1,
      'createdAt': now,
      'updatedAt': now,
    });
    await firestore.collection('users').doc('disciple-1').set({
      'elijahFamilyId': 'family-1',
      'mentorConnected': true,
      'mentorId': 'mentor-1',
      'mentorName': 'Mentor One',
      'mentorRequestStatus': 'accepted',
      'mentorConnectedAt': now,
      'mentorAcceptanceSeen': false,
      'journeyType': 'with_mentor',
    });
    final progressRef = firestore.collection('user_progress').doc('disciple-1');
    await progressRef.set({
      'journeyType': 'with_mentor',
      'currentLessonId': 'week01_day01',
    });
    await progressRef.collection('lesson_progress').doc('week01_day01').set({
      'completed': false,
      'currentStage': 'connect',
      'completedStages': 2,
      'totalStages': 6,
      'stages': {
        'preCheckin': true,
        'checkIn': true,
        'connect': false,
        'discover': false,
        'challenge': false,
        'stillThirsty': false,
      },
    });
    await firestore
        .collection('mentor_invites')
        .doc('disciple-1_mentor-1')
        .set({
      'mentorId': 'mentor-1',
      'discipleId': 'disciple-1',
      'status': 'accepted',
    });
    await firestore.collection('family_chats').doc('family-1').set({
      'memberCount': 1,
    });
    await firestore
        .collection('family_chats')
        .doc('family-1')
        .collection('participants')
        .doc('disciple-1')
        .set({'userId': 'disciple-1'});

    final result =
        await repository.removeDiscipleFromFamily('disciple-1', 'family-1');

    expect(result.oldFamilyName, 'North Family');
    expect(
      (await firestore.collection('elijah_families').doc('family-1').get())
          .data()?['memberCount'],
      0,
    );
    expect(
      (await firestore.collection('family_chats').doc('family-1').get())
          .data()?['memberCount'],
      0,
    );
    expect(
      (await firestore.collection('users').doc('disciple-1').get())
          .data()
          ?.containsKey('elijahFamilyId'),
      isFalse,
    );
    final discipleData =
        (await firestore.collection('users').doc('disciple-1').get()).data()!;
    expect(discipleData['mentorConnected'], isFalse);
    expect(discipleData['mentorId'], isNull);
    expect(discipleData['mentorName'], isNull);
    expect(discipleData['mentorRequestStatus'], isNull);
    expect(discipleData['journeyType'], 'without_mentor');
    expect(discipleData['mentorAcceptanceSeen'], isTrue);
    final progressData = (await progressRef.get()).data()!;
    expect(progressData['journeyType'], 'without_mentor');
    final lessonProgressData = (await progressRef
            .collection('lesson_progress')
            .doc('week01_day01')
            .get())
        .data()!;
    expect(lessonProgressData['currentStage'], 'connect');
    expect(lessonProgressData['completedStages'], 1);
    expect(lessonProgressData['totalStages'], 5);
    expect(
      (await firestore
              .collection('mentor_invites')
              .doc('disciple-1_mentor-1')
              .get())
          .data()?['status'],
      'cancelled',
    );
    expect(
      (await firestore
              .collection('family_chats')
              .doc('family-1')
              .collection('participants')
              .doc('disciple-1')
              .get())
          .exists,
      isFalse,
    );
  });

  test('moves a disciple between families owned by the same mentor', () async {
    final now = DateTime(2026, 1, 1);
    for (final entry in [
      ('family-old', 1),
      ('family-new', 0),
    ]) {
      await firestore.collection('elijah_families').doc(entry.$1).set({
        'familyName': entry.$1,
        'mentorId': 'mentor-1',
        'memberCount': entry.$2,
        'createdAt': now,
        'updatedAt': now,
      });
      await firestore.collection('family_chats').doc(entry.$1).set({
        'memberCount': entry.$2,
      });
    }
    await firestore.collection('users').doc('disciple-1').set({
      'firstName': 'Disciple',
      'role': 'disciple',
      'elijahFamilyId': 'family-old',
    });
    await firestore
        .collection('family_chats')
        .doc('family-old')
        .collection('participants')
        .doc('disciple-1')
        .set({'userId': 'disciple-1'});

    final result =
        await repository.assignDiscipleToFamily('disciple-1', 'family-new');

    expect(result.oldFamilyId, 'family-old');
    expect(result.newFamilyId, 'family-new');
    expect(
      (await firestore.collection('users').doc('disciple-1').get())
          .data()?['elijahFamilyId'],
      'family-new',
    );
    expect(
      (await firestore.collection('elijah_families').doc('family-old').get())
          .data()?['memberCount'],
      0,
    );
    expect(
      (await firestore.collection('elijah_families').doc('family-new').get())
          .data()?['memberCount'],
      1,
    );
  });

  test('creates family ownership with normalized mentor username', () async {
    final familyId = await repository.createFamily(
      mentorId: ' Mentor-One ',
      familyName: 'New Family',
    );

    final family =
        await firestore.collection('elijah_families').doc(familyId).get();
    expect(family.data()?['mentorId'], 'mentor-one');
    expect(family.data()?['createdBy'], 'mentor-one');
  });

  test('does not reassign from a family owned by a different mentor', () async {
    final now = DateTime(2026, 1, 1);
    await firestore.collection('elijah_families').doc('family-old').set({
      'familyName': 'Old Family',
      'mentorId': 'mentor-other',
      'memberCount': 1,
      'createdAt': now,
      'updatedAt': now,
    });
    await firestore.collection('elijah_families').doc('family-new').set({
      'familyName': 'New Family',
      'mentorId': 'mentor-1',
      'memberCount': 0,
      'createdAt': now,
      'updatedAt': now,
    });
    await firestore.collection('users').doc('disciple-1').set({
      'role': 'disciple',
      'elijahFamilyId': 'family-old',
    });
    await firestore.collection('family_chats').doc('family-old').set({
      'memberCount': 1,
    });
    await firestore.collection('family_chats').doc('family-new').set({
      'memberCount': 0,
    });

    await expectLater(
      repository.assignDiscipleToFamily('disciple-1', 'family-new'),
      throwsA(isA<StateError>()),
    );
    expect(
      (await firestore.collection('users').doc('disciple-1').get())
          .data()?['elijahFamilyId'],
      'family-old',
    );
  });

  test('completion check ignores a promoted mentor retained in the family',
      () async {
    await firestore.collection('users').doc('disciple-1').set({
      'role': 'disciple',
      'elijahFamilyId': 'family-1',
      'mentorConnected': true,
    });
    await firestore.collection('users').doc('mentor-1').set({
      'role': 'mentor',
      'elijahFamilyId': 'family-1',
    });
    await firestore.collection('user_progress').doc('disciple-1').set({
      'programCompleted': true,
      'completedLessons': 60,
    });

    final result = await repository.startLessonForFamily(
      mentorId: 'mentor-1',
      familyId: 'family-1',
    );

    expect(result.status, StartLessonStatus.completed);
  });

  test('recognizes a completed final attendance for a legacy family lesson',
      () async {
    await firestore.collection('users').doc('disciple-1').set({
      'role': 'disciple',
      'elijahFamilyId': 'family-1',
    });
    await firestore.collection('user_progress').doc('disciple-1').set({
      'completedLessons': 59,
      'programCompleted': false,
    });
    await firestore
        .collection('attendance')
        .doc('family-1_week12_day05_week12_day05')
        .set({
      'lessonCompleted': true,
    });
    await firestore.collection('family_active_lessons').doc('family-1').set({
      'familyId': 'family-1',
      'lessonId': 'week12_day05',
      'week': 12,
      'day': 5,
    });

    final activeLesson =
        await repository.watchFamilyActiveLesson('family-1').first;
    expect(activeLesson?.programCompleted, isTrue);

    final result = await repository.startLessonForFamily(
      mentorId: 'mentor-1',
      familyId: 'family-1',
    );

    expect(result.status, StartLessonStatus.completed);
    expect(
      (await firestore
              .collection('family_active_lessons')
              .doc('family-1')
              .get())
          .data()?['programCompleted'],
      isTrue,
    );
  });
}
