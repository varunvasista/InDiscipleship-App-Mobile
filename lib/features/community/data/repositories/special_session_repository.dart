import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:indiscipleship/features/profile/data/models/user_profile_model.dart';
import 'package:indiscipleship/models/attendance_model.dart';

import '../models/special_session_request_model.dart';

class SpecialSessionRepository {
  final FirebaseFirestore _firestore;

  SpecialSessionRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection('special_session_requests');

  Stream<List<FamilyAttendanceModel>> watchAbsentLessons({
    required String familyId,
    required String discipleId,
    required String discipleFirebaseUid,
  }) {
    return _firestore
        .collection('attendance')
        .where('familyId', isEqualTo: familyId)
        .where('discipleFirebaseUids', arrayContains: discipleFirebaseUid)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map(FamilyAttendanceModel.fromFirestore)
            .where((attendance) =>
                attendance.records[discipleId]?.status ==
                AttendanceStatus.absent)
            .toList()
          ..sort((a, b) {
            final weekOrder = b.week.compareTo(a.week);
            return weekOrder != 0 ? weekOrder : b.day.compareTo(a.day);
          }));
  }

  Stream<List<SpecialSessionRequestModel>> watchMentorRequests(
    String mentorId,
  ) {
    return _requests.where('mentorId', isEqualTo: mentorId).snapshots().map(
        (snapshot) =>
            snapshot.docs.map(SpecialSessionRequestModel.fromFirestore).toList()
              ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt)));
  }

  Stream<List<SpecialSessionRequestModel>> watchDiscipleRequests(
    String discipleId,
  ) {
    return _requests.where('discipleId', isEqualTo: discipleId).snapshots().map(
        (snapshot) =>
            snapshot.docs.map(SpecialSessionRequestModel.fromFirestore).toList()
              ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt)));
  }

  Future<void> requestMissedLesson({
    required FamilyAttendanceModel attendance,
    required UserProfileModel disciple,
  }) async {
    if (disciple.uid.isEmpty ||
        disciple.elijahFamilyId != attendance.familyId ||
        attendance.records[disciple.uid]?.status != AttendanceStatus.absent) {
      throw StateError('The selected missed lesson is not in your family.');
    }

    final requestId =
        '${attendance.familyId}_${attendance.lessonId}_${disciple.uid}';
    final requestRef = _requests.doc(requestId);
    final familySnapshot = await _firestore
        .collection('elijah_families')
        .doc(attendance.familyId)
        .get();
    if (!familySnapshot.exists) {
      throw StateError('The family could not be found.');
    }
    final familyData = familySnapshot.data()!;
    final mentorId = familyData['mentorId'] as String? ?? '';
    if (mentorId.isEmpty) {
      throw StateError('The family has no assigned mentor.');
    }

    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(requestRef);
      if (existing.exists) {
        final status = existing.data()?['status'];
        if (status == SpecialSessionStatus.pending.name ||
            status == SpecialSessionStatus.scheduled.name ||
            status == SpecialSessionStatus.started.name) {
          throw StateError('A request for this lesson is already active.');
        }
      }

      transaction.set(requestRef, {
        'familyId': attendance.familyId,
        'familyName': attendance.familyName,
        'mentorId': mentorId,
        'discipleId': disciple.uid,
        'discipleName': disciple.fullName,
        'lessonId': attendance.lessonId,
        'week': attendance.week,
        'day': attendance.day,
        'status': SpecialSessionStatus.pending.name,
        'requestedAt': FieldValue.serverTimestamp(),
        'scheduledAt': null,
        'startedAt': null,
        'completedAt': null,
      });
    });
  }

  Future<void> scheduleRequest({
    required SpecialSessionRequestModel request,
    required DateTime scheduledAt,
  }) async {
    if (request.status != SpecialSessionStatus.pending) {
      throw StateError('Only pending requests can be scheduled.');
    }
    if (!scheduledAt.isAfter(DateTime.now())) {
      throw StateError('The session must be scheduled for a future time.');
    }
    await _requests.doc(request.id).update({
      'status': SpecialSessionStatus.scheduled.name,
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markStarted(SpecialSessionRequestModel request) async {
    if (request.status != SpecialSessionStatus.scheduled) {
      throw StateError('Only scheduled sessions can be started.');
    }
    await _requests.doc(request.id).update({
      'status': SpecialSessionStatus.started.name,
      'startedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markCompleted(String requestId) async {
    final requestRef = _requests.doc(requestId);
    await _firestore.runTransaction((transaction) async {
      final requestSnapshot = await transaction.get(requestRef);
      if (!requestSnapshot.exists) {
        throw StateError('The special-session request could not be found.');
      }
      if (requestSnapshot.data()?['status'] ==
          SpecialSessionStatus.completed.name) {
        return;
      }
      if (requestSnapshot.data()?['status'] !=
          SpecialSessionStatus.started.name) {
        throw StateError('Only a started session can be completed.');
      }
      transaction.update(requestRef, {
        'status': SpecialSessionStatus.completed.name,
        'completedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> rejectRequest(String requestId) async {
    await _requests.doc(requestId).update({
      'status': SpecialSessionStatus.rejected.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
