import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:indiscipleship/repositories/attendance_repository.dart';
import 'package:indiscipleship/models/attendance_model.dart';
import 'package:indiscipleship/features/user_progress/data/repositories/user_progress_repository.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late AttendanceRepository attendanceRepo;

  setUp(() async {
    fakeFirestore = FakeFirebaseFirestore();
    attendanceRepo = AttendanceRepository(firestore: fakeFirestore);

    await fakeFirestore.collection('elijah_families').doc('family1').set({
      'id': 'family1',
      'mentorId': 'mentor1',
    });

    await fakeFirestore.collection('family_active_lessons').doc('family1').set({
      'familyId': 'family1',
      'lessonId': 'lesson1',
      'week': 1,
      'day': 1,
    });
  });

  group('AttendanceRepository Tests', () {
    test('saveAttendance creates a new record successfully', () async {
      final model = FamilyAttendanceModel(
        id: '',
        familyId: 'family1',
        familyName: 'Family One',
        lessonId: 'lesson1',
        week: 1,
        day: 1,
        status: AttendanceDocumentStatus.draft,
        markedBy: 'mentor1',
        mentorName: 'Mentor One',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        records: {},
      );

      final result = await attendanceRepo.saveAttendance(
          attendanceModel: model, currentMentorUid: 'mentor1');

      expect(result.success, isTrue);
      expect(result.alreadyCompleted, isFalse);

      final doc = await attendanceRepo.getAttendance(
        familyId: 'family1',
        lessonId: 'lesson1',
        week: 1,
        day: 1,
      );

      expect(doc, isNotNull);
      expect(doc!.status, equals(AttendanceDocumentStatus.draft));
    });

    test('saving attendance does not advance the student lesson', () async {
      const discipleId = 'disciple1';
      const lessonId = 'week02_day03';
      await fakeFirestore
          .collection('family_active_lessons')
          .doc('family1')
          .set({
        'familyId': 'family1',
        'lessonId': lessonId,
        'week': 2,
        'day': 3,
      });
      await fakeFirestore.collection('users').doc('mentor1').set({
        'role': 'mentor',
      });
      await fakeFirestore.collection('users').doc(discipleId).set({
        'role': 'disciple',
        'mentorConnected': true,
        'elijahFamilyId': 'family1',
        'firebaseUid': 'firebase-disciple1',
        'currentWeek': 2,
        'currentDay': 3,
      });
      await fakeFirestore.collection('user_progress').doc(discipleId).set({
        'uid': discipleId,
        'journeyType': 'with_mentor',
        'currentWeek': 2,
        'currentDay': 3,
        'currentLessonId': lessonId,
        'completedLessons': 7,
      });

      final now = DateTime.now();
      final attendance = FamilyAttendanceModel(
        id: '',
        familyId: 'family1',
        familyName: 'Family One',
        lessonId: lessonId,
        week: 2,
        day: 3,
        status: AttendanceDocumentStatus.completed,
        markedBy: 'mentor1',
        mentorName: 'Mentor One',
        createdAt: now,
        updatedAt: now,
        completedAt: now,
        records: {
          discipleId: DiscipleAttendanceRecord(
            discipleName: 'Disciple One',
            status: AttendanceStatus.present,
            markedAt: now,
          ),
        },
      );

      final result = await attendanceRepo.saveAttendance(
        attendanceModel: attendance,
        currentMentorUid: 'mentor1',
        userProgressRepository:
            UserProgressRepositoryImpl(firestore: fakeFirestore),
      );

      expect(result.success, isTrue);
      final savedAttendance = await fakeFirestore
          .collection('attendance')
          .doc('family1_week02_day03_week02_day03')
          .get();
      expect(savedAttendance.data()?['discipleFirebaseUids'],
          ['firebase-disciple1']);
      final progress =
          await fakeFirestore.collection('user_progress').doc(discipleId).get();
      expect(progress.data()?['currentWeek'], 2);
      expect(progress.data()?['currentDay'], 3);
      expect(progress.data()?['currentLessonId'], lessonId);
      expect(progress.data()?['completedLessons'], 7);
      expect(
        await fakeFirestore
            .collection('user_progress')
            .doc(discipleId)
            .collection('lesson_progress')
            .doc(lessonId)
            .get()
            .then((doc) => doc.exists),
        isFalse,
      );
    });

    test('special-session attendance corrects only the requested disciple',
        () async {
      const discipleId = 'disciple1';
      const otherDiscipleId = 'disciple2';
      const lessonId = 'week02_day03';
      const requestId = 'family1_week02_day03_disciple1';
      final now = DateTime.now();

      await fakeFirestore.collection('users').doc(discipleId).set({
        'firebaseUid': 'firebase-disciple1',
        'role': 'disciple',
        'mentorConnected': true,
        'elijahFamilyId': 'family1',
      });
      await fakeFirestore.collection('users').doc('mentor1').set({
        'role': 'mentor',
      });
      await fakeFirestore.collection('users').doc(otherDiscipleId).set({
        'firebaseUid': 'firebase-disciple2',
      });
      await fakeFirestore.collection('user_progress').doc(discipleId).set({
        'uid': discipleId,
        'journeyType': 'with_mentor',
        'currentWeek': 12,
        'currentDay': 5,
        'currentLessonId': 'week12_day05',
        'completedLessons': 60,
        'programCompleted': true,
      });
      await fakeFirestore
          .collection('special_session_requests')
          .doc(requestId)
          .set({
        'familyId': 'family1',
        'lessonId': lessonId,
        'week': 2,
        'day': 3,
        'discipleId': discipleId,
        'status': 'started',
      });

      final existingAttendance = FamilyAttendanceModel(
        id: '',
        familyId: 'family1',
        familyName: 'Family One',
        lessonId: lessonId,
        week: 2,
        day: 3,
        status: AttendanceDocumentStatus.completed,
        markedBy: 'mentor1',
        mentorName: 'Mentor One',
        createdAt: now,
        updatedAt: now,
        completedAt: now,
        records: {
          discipleId: DiscipleAttendanceRecord(
            discipleName: 'Disciple One',
            status: AttendanceStatus.absent,
            markedAt: now,
            isPreviousChallenge: false,
          ),
          otherDiscipleId: DiscipleAttendanceRecord(
            discipleName: 'Disciple Two',
            status: AttendanceStatus.present,
            markedAt: now,
            isPreviousChallenge: true,
          ),
        },
      );
      await fakeFirestore
          .collection('attendance')
          .doc('family1_week02_day03_week02_day03')
          .set({
        ...existingAttendance.toFirestore(),
        'lessonCompleted': true,
      });

      final updatedAttendance = existingAttendance.copyWith(
        records: {
          discipleId: DiscipleAttendanceRecord(
            discipleName: 'Disciple One',
            status: AttendanceStatus.present,
            markedAt: now,
            isPreviousChallenge: false,
          ),
        },
      );
      final result = await attendanceRepo.saveAttendance(
        attendanceModel: updatedAttendance,
        currentMentorUid: 'mentor1',
        isCorrection: true,
        specialSessionRequestId: requestId,
        specialSessionDiscipleId: discipleId,
        userProgressRepository:
            UserProgressRepositoryImpl(firestore: fakeFirestore),
      );

      expect(result.success, isTrue);
      final saved = await attendanceRepo.getAttendance(
        familyId: 'family1',
        lessonId: lessonId,
        week: 2,
        day: 3,
      );
      expect(saved!.records[discipleId]!.status, AttendanceStatus.present);
      expect(saved.records[otherDiscipleId]!.status, AttendanceStatus.present);
      expect(saved.attendanceCorrections, hasLength(1));
      expect(saved.attendanceCorrections.single.discipleId, discipleId);
      expect(
        await fakeFirestore
            .collection('user_progress')
            .doc(discipleId)
            .collection('lesson_progress')
            .doc(lessonId)
            .get()
            .then((doc) => doc.exists),
        isFalse,
      );
      expect(
        (await fakeFirestore
                .collection('attendance')
                .doc('family1_week01_day01_week01_day01')
                .get())
            .exists,
        isFalse,
      );

      final activeLesson = await fakeFirestore
          .collection('family_active_lessons')
          .doc('family1')
          .get();
      expect(activeLesson.data()?['lessonId'], 'lesson1');
    });

    test('saveAttendance allows updates to draft records', () async {
      final model = FamilyAttendanceModel(
        id: '',
        familyId: 'family1',
        familyName: 'Family One',
        lessonId: 'lesson1',
        week: 1,
        day: 1,
        status: AttendanceDocumentStatus.draft,
        markedBy: 'mentor1',
        mentorName: 'Mentor One',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        records: {
          'disciple1': DiscipleAttendanceRecord(
            discipleName: 'Disciple One',
            status: AttendanceStatus.present,
            markedAt: DateTime.now(),
          )
        },
      );

      // Save initially as draft
      await attendanceRepo.saveAttendance(
          attendanceModel: model, currentMentorUid: 'mentor1');

      // Update the draft
      final updateModel = model.copyWith(records: {
        'disciple1': DiscipleAttendanceRecord(
          discipleName: 'Disciple One',
          status: AttendanceStatus.absent,
          markedAt: DateTime.now(),
        )
      });

      final updateResult = await attendanceRepo.saveAttendance(
          attendanceModel: updateModel, currentMentorUid: 'mentor1');

      expect(updateResult.success, isTrue);

      final doc = await attendanceRepo.getAttendance(
        familyId: 'family1',
        lessonId: 'lesson1',
        week: 1,
        day: 1,
      );

      expect(
          doc!.records['disciple1']!.status, equals(AttendanceStatus.absent));
    });

    test('saveAttendance prevents overwriting a completed record', () async {
      final completedModel = FamilyAttendanceModel(
        id: '',
        familyId: 'family1',
        familyName: 'Family One',
        lessonId: 'lesson1',
        week: 1,
        day: 1,
        status: AttendanceDocumentStatus.completed,
        markedBy: 'mentor1',
        mentorName: 'Mentor One',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        completedAt: DateTime.now(),
        records: {
          'disciple1': DiscipleAttendanceRecord(
            discipleName: 'Disciple One',
            status: AttendanceStatus.present,
            markedAt: DateTime.now(),
          )
        },
      );

      // Save as completed
      await attendanceRepo.saveAttendance(
          attendanceModel: completedModel, currentMentorUid: 'mentor1');

      // Try to overwrite
      final attemptModel = completedModel
          .copyWith(status: AttendanceDocumentStatus.draft, records: {
        'disciple1': DiscipleAttendanceRecord(
          discipleName: 'Disciple One',
          status: AttendanceStatus.absent,
          markedAt: DateTime.now(),
        )
      });

      final result = await attendanceRepo.saveAttendance(
          attendanceModel: attemptModel, currentMentorUid: 'mentor1');

      expect(result.success, isFalse);
      expect(result.alreadyCompleted, isTrue);

      // Verify the record was not changed
      final doc = await attendanceRepo.getAttendance(
        familyId: 'family1',
        lessonId: 'lesson1',
        week: 1,
        day: 1,
      );

      expect(doc!.status, equals(AttendanceDocumentStatus.completed));
      expect(
          doc.records['disciple1']!.status, equals(AttendanceStatus.present));
    });

    test(
        'saveAttendance allows correction from Absent to Present for completed record',
        () async {
      final completedModel = FamilyAttendanceModel(
        id: '',
        familyId: 'family1',
        familyName: 'Family One',
        lessonId: 'lesson1',
        week: 1,
        day: 1,
        status: AttendanceDocumentStatus.completed,
        markedBy: 'mentor1',
        mentorName: 'Mentor One',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        completedAt: DateTime.now(),
        records: {
          'disciple1': DiscipleAttendanceRecord(
            discipleName: 'Disciple One',
            status: AttendanceStatus.absent,
            markedAt: DateTime.now(),
          )
        },
      );

      // Save as completed initially with Absent
      await attendanceRepo.saveAttendance(
          attendanceModel: completedModel, currentMentorUid: 'mentor1');
      await fakeFirestore
          .collection('attendance')
          .doc('family1_lesson1_week01_day01')
          .update({'lessonCompleted': true});

      // Attempt to correct to Present
      final correctionModel = completedModel.copyWith(records: {
        'disciple1': DiscipleAttendanceRecord(
          discipleName: 'Disciple One',
          status: AttendanceStatus.present,
          markedAt: DateTime.now(),
        )
      });

      final result = await attendanceRepo.saveAttendance(
          attendanceModel: correctionModel,
          currentMentorUid: 'mentor1',
          isCorrection: true);

      expect(result.success, isTrue);

      final doc = await attendanceRepo.getAttendance(
        familyId: 'family1',
        lessonId: 'lesson1',
        week: 1,
        day: 1,
      );

      expect(
          doc!.records['disciple1']!.status, equals(AttendanceStatus.present));
      expect(doc.attendanceCorrections.length, equals(1));
      expect(doc.attendanceCorrections.first.discipleId, equals('disciple1'));
      expect(doc.attendanceCorrections.first.previousStatus,
          equals(AttendanceStatus.absent));
      expect(doc.attendanceCorrections.first.newStatus,
          equals(AttendanceStatus.present));
      expect(
        (await fakeFirestore
                .collection('attendance')
                .doc('family1_lesson1_week01_day01')
                .get())
            .data()?['lessonCompleted'],
        isTrue,
      );
    });

    test('saveAttendance persists follow-up changes on completed attendance',
        () async {
      final completedModel = FamilyAttendanceModel(
        id: '',
        familyId: 'family1',
        familyName: 'Family One',
        lessonId: 'lesson1',
        week: 1,
        day: 1,
        status: AttendanceDocumentStatus.completed,
        markedBy: 'mentor1',
        mentorName: 'Mentor One',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        completedAt: DateTime.now(),
        records: {
          'disciple1': DiscipleAttendanceRecord(
            discipleName: 'Disciple One',
            status: AttendanceStatus.present,
            markedAt: DateTime.now(),
            isPreviousChallenge: false,
          )
        },
      );

      await attendanceRepo.saveAttendance(
        attendanceModel: completedModel,
        currentMentorUid: 'mentor1',
      );

      final followUpUpdate = completedModel.copyWith(records: {
        'disciple1': DiscipleAttendanceRecord(
          discipleName: 'Disciple One',
          status: AttendanceStatus.present,
          markedAt: DateTime.now(),
          isPreviousChallenge: true,
        )
      });

      final result = await attendanceRepo.saveAttendance(
        attendanceModel: followUpUpdate,
        currentMentorUid: 'mentor1',
        isCorrection: true,
      );

      expect(result.success, isTrue);

      final saved = await attendanceRepo.getAttendance(
        familyId: 'family1',
        lessonId: 'lesson1',
        week: 1,
        day: 1,
      );
      expect(saved!.records['disciple1']!.isPreviousChallenge, isTrue);
    });

    test(
        'saveAttendance rejects correction from Present to Absent for completed record',
        () async {
      final completedModel = FamilyAttendanceModel(
        id: '',
        familyId: 'family1',
        familyName: 'Family One',
        lessonId: 'lesson1',
        week: 1,
        day: 1,
        status: AttendanceDocumentStatus.completed,
        markedBy: 'mentor1',
        mentorName: 'Mentor One',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        completedAt: DateTime.now(),
        records: {
          'disciple1': DiscipleAttendanceRecord(
            discipleName: 'Disciple One',
            status: AttendanceStatus.present,
            markedAt: DateTime.now(),
          )
        },
      );

      // Save as completed initially with Present
      await attendanceRepo.saveAttendance(
          attendanceModel: completedModel, currentMentorUid: 'mentor1');

      // Attempt to correct to Absent
      final correctionModel = completedModel.copyWith(records: {
        'disciple1': DiscipleAttendanceRecord(
          discipleName: 'Disciple One',
          status: AttendanceStatus.absent,
          markedAt: DateTime.now(),
        )
      });

      final result = await attendanceRepo.saveAttendance(
          attendanceModel: correctionModel,
          currentMentorUid: 'mentor1',
          isCorrection: true);

      expect(result.success, isFalse);
      expect(result.error, contains('cannot be changed back to Absent'));

      final doc = await attendanceRepo.getAttendance(
        familyId: 'family1',
        lessonId: 'lesson1',
        week: 1,
        day: 1,
      );

      expect(
          doc!.records['disciple1']!.status, equals(AttendanceStatus.present));
      expect(doc.attendanceCorrections, isEmpty);
    });
  });
}
