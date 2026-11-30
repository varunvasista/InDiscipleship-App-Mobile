import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/features/community/data/models/special_session_request_model.dart';
import 'package:indiscipleship/features/community/data/repositories/special_session_repository.dart';
import 'package:indiscipleship/features/profile/data/models/user_profile_model.dart';
import 'package:indiscipleship/models/attendance_model.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late SpecialSessionRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = SpecialSessionRepository(firestore: firestore);
  });

  test('only returns lessons where the disciple was marked absent', () async {
    await firestore.collection('attendance').doc('absent').set({
      'familyId': 'family-1',
      'familyName': 'Family One',
      'lessonId': 'week01_day01',
      'week': 1,
      'day': 1,
      'discipleFirebaseUids': ['firebase-disciple-1'],
      'records': {
        'disciple-1': {'status': 'absent'},
      },
    });
    await firestore.collection('attendance').doc('present').set({
      'familyId': 'family-1',
      'familyName': 'Family One',
      'lessonId': 'week01_day02',
      'week': 1,
      'day': 2,
      'discipleFirebaseUids': ['firebase-disciple-1'],
      'records': {
        'disciple-1': {'status': 'present'},
      },
    });

    final lessons = await repository
        .watchAbsentLessons(
          familyId: 'family-1',
          discipleId: 'disciple-1',
          discipleFirebaseUid: 'firebase-disciple-1',
        )
        .first;

    expect(lessons.map((lesson) => lesson.id), ['absent']);
  });

  test('returns an empty request list when the mentor has no requests',
      () async {
    final requests = await repository.watchMentorRequests('mentor-1').first;

    expect(requests, isEmpty);
  });

  test('disciple request stream exposes request status for the absent chapter',
      () async {
    await firestore
        .collection('special_session_requests')
        .doc('family-1_week01_day01_disciple-1')
        .set({
      'familyId': 'family-1',
      'lessonId': 'week01_day01',
      'discipleId': 'disciple-1',
      'status': 'pending',
      'requestedAt': DateTime.now(),
    });

    final requests = await repository.watchDiscipleRequests('disciple-1').first;

    expect(requests, hasLength(1));
    expect(requests.single.lessonId, 'week01_day01');
    expect(requests.single.status, SpecialSessionStatus.pending);
  });

  test('request can be scheduled, started, and completed', () async {
    await firestore.collection('elijah_families').doc('family-1').set({
      'familyName': 'Family One',
      'mentorId': 'mentor-1',
    });
    final attendance = FamilyAttendanceModel(
      id: 'attendance-1',
      familyId: 'family-1',
      familyName: 'Family One',
      lessonId: 'week01_day01',
      week: 1,
      day: 1,
      markedBy: 'mentor-1',
      mentorName: 'Mentor',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      records: {
        'disciple-1': DiscipleAttendanceRecord(
          discipleName: 'Disciple',
          status: AttendanceStatus.absent,
        ),
      },
    );
    final disciple = UserProfileModel(
      uid: 'disciple-1',
      fullName: 'Disciple',
      username: 'disciple',
      language: 'English',
      journeyType: 'with_mentor',
      elijahFamilyId: 'family-1',
    );

    await repository.requestMissedLesson(
      attendance: attendance,
      disciple: disciple,
    );
    final ref = firestore
        .collection('special_session_requests')
        .doc('family-1_week01_day01_disciple-1');
    final initial = await ref.get();
    expect(initial.data()?['status'], 'pending');

    final request = SpecialSessionRequestModel.fromFirestore(initial);
    await repository.scheduleRequest(
      request: request,
      scheduledAt: DateTime.now().add(const Duration(days: 1)),
    );
    final scheduled = SpecialSessionRequestModel.fromFirestore(await ref.get());
    expect(scheduled.status, SpecialSessionStatus.scheduled);
    expect(scheduled.scheduledAt, isNotNull);

    await repository.markStarted(scheduled);
    expect((await ref.get()).data()?['status'], 'started');
    await repository.markCompleted(request.id);
    await repository.markCompleted(request.id);
    expect((await ref.get()).data()?['status'], 'completed');
  });

  test('rejects duplicate active requests and past schedules', () async {
    await firestore.collection('elijah_families').doc('family-1').set({
      'familyName': 'Family One',
      'mentorId': 'mentor-1',
    });
    final attendance = FamilyAttendanceModel(
      id: 'attendance-1',
      familyId: 'family-1',
      familyName: 'Family One',
      lessonId: 'week01_day01',
      week: 1,
      day: 1,
      markedBy: 'mentor-1',
      mentorName: 'Mentor',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      records: {
        'disciple-1': DiscipleAttendanceRecord(
          discipleName: 'Disciple',
          status: AttendanceStatus.absent,
        ),
      },
    );
    final disciple = UserProfileModel(
      uid: 'disciple-1',
      fullName: 'Disciple',
      username: 'disciple',
      language: 'English',
      journeyType: 'with_mentor',
      elijahFamilyId: 'family-1',
    );

    await repository.requestMissedLesson(
      attendance: attendance,
      disciple: disciple,
    );
    await expectLater(
      repository.requestMissedLesson(
        attendance: attendance,
        disciple: disciple,
      ),
      throwsStateError,
    );

    final request = SpecialSessionRequestModel.fromFirestore(
      await firestore
          .collection('special_session_requests')
          .doc('family-1_week01_day01_disciple-1')
          .get(),
    );
    await expectLater(
      repository.scheduleRequest(
        request: request,
        scheduledAt: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
      throwsStateError,
    );
  });
}
