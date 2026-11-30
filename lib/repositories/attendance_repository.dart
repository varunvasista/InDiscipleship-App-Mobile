import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/models/attendance_model.dart';

import '../features/mentor/domain/models/family_active_lesson_model.dart';
import 'package:flutter/foundation.dart';
import '../features/user_progress/data/repositories/user_progress_repository.dart';

class AttendanceSaveResult {
  final bool success;
  final bool alreadyCompleted;
  final String? error;

  AttendanceSaveResult._({
    required this.success,
    this.alreadyCompleted = false,
    this.error,
  });

  factory AttendanceSaveResult.success() =>
      AttendanceSaveResult._(success: true);
  factory AttendanceSaveResult.alreadyCompleted() =>
      AttendanceSaveResult._(success: false, alreadyCompleted: true);
  factory AttendanceSaveResult.error(String msg) =>
      AttendanceSaveResult._(success: false, error: msg);
}

class AttendanceRepository {
  final FirebaseFirestore _firestore;

  AttendanceRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _attendanceCollection =>
      _firestore.collection('attendance');

  String _getDocumentId(String familyId, String lessonId, int week, int day) {
    final paddedWeek = week.toString().padLeft(2, '0');
    final paddedDay = day.toString().padLeft(2, '0');
    return '${familyId}_${lessonId}_week${paddedWeek}_day$paddedDay';
  }

  /// Fetches the attendance document.
  Future<FamilyAttendanceModel?> getAttendance({
    required String familyId,
    required String lessonId,
    required int week,
    required int day,
  }) async {
    final docId = _getDocumentId(familyId, lessonId, week, day);
    final doc = await _attendanceCollection.doc(docId).get();

    if (doc.exists) {
      return FamilyAttendanceModel.fromFirestore(doc);
    }
    return null;
  }

  /// Streams the attendance document.
  Stream<FamilyAttendanceModel?> watchAttendance({
    required String familyId,
    required String lessonId,
    required int week,
    required int day,
  }) {
    final docId = _getDocumentId(familyId, lessonId, week, day);
    return _attendanceCollection.doc(docId).snapshots().map((doc) {
      if (doc.exists) {
        return FamilyAttendanceModel.fromFirestore(doc);
      }
      return null;
    });
  }

  /// Saves the family attendance using a transaction.
  /// If the document is already 'completed', it aborts and returns alreadyCompleted.
  Future<AttendanceSaveResult> saveAttendance({
    required FamilyAttendanceModel attendanceModel,
    required String currentMentorUid,
    bool isCorrection = false,
    String? specialSessionRequestId,
    String? specialSessionDiscipleId,
    UserProgressRepository? userProgressRepository,
  }) async {
    if ((specialSessionRequestId == null) !=
        (specialSessionDiscipleId == null)) {
      return AttendanceSaveResult.error(
        'Special-session details are incomplete.',
      );
    }
    final isSpecialSession = specialSessionRequestId != null;
    if (isSpecialSession &&
        (specialSessionDiscipleId == null ||
            attendanceModel.records.length != 1 ||
            !attendanceModel.records.containsKey(specialSessionDiscipleId))) {
      return AttendanceSaveResult.error(
        'Special-session attendance must contain only the requested disciple.',
      );
    }

    debugPrint('========== ATTENDANCE SAVE STARTED ==========');
    debugPrint('Family: ${attendanceModel.familyId}');
    debugPrint('Lesson: ${attendanceModel.lessonId}');
    debugPrint('Week: ${attendanceModel.week}');
    debugPrint('Day: ${attendanceModel.day}');
    debugPrint('Mentor: $currentMentorUid');
    debugPrint('Records: ${attendanceModel.records.length}');

    final docId = _getDocumentId(
      attendanceModel.familyId,
      attendanceModel.lessonId,
      attendanceModel.week,
      attendanceModel.day,
    );
    final docRef = _attendanceCollection.doc(docId);

    try {
      final result = await _firestore.runTransaction((transaction) async {
        debugPrint('Transaction Started');

        debugPrint('Reading attendance doc: $docId');
        final docSnapshot = await transaction.get(docRef);
        debugPrint('Exists: ${docSnapshot.exists}');

        List<String> correctedDiscipleIds = [];
        List<AttendanceCorrection> newCorrections = [];

        if (docSnapshot.exists) {
          final existing = FamilyAttendanceModel.fromFirestore(docSnapshot);
          if (existing.status == AttendanceDocumentStatus.completed) {
            if (!isCorrection) {
              debugPrint('Attendance already completed');
              return AttendanceSaveResult.alreadyCompleted();
            }

            // Correction Logic
            for (final entry in attendanceModel.records.entries) {
              final discipleId = entry.key;
              final newStatus = entry.value.status;
              final oldStatus = existing.records[discipleId]?.status ??
                  AttendanceStatus.unmarked;

              if (newStatus != oldStatus) {
                if (oldStatus == AttendanceStatus.present) {
                  return AttendanceSaveResult.error(
                      'This disciple has already been marked Present. Attendance cannot be changed back to Absent.');
                }
                if (oldStatus == AttendanceStatus.absent &&
                    newStatus == AttendanceStatus.present) {
                  correctedDiscipleIds.add(discipleId);
                  newCorrections.add(AttendanceCorrection(
                    discipleId: discipleId,
                    previousStatus: oldStatus,
                    newStatus: newStatus,
                    updatedAt: DateTime.now(),
                    updatedBy: currentMentorUid,
                  ));
                }
              }
            }

            final hasChallengeUpdates =
                attendanceModel.records.entries.any((entry) {
              final oldChallenge =
                  existing.records[entry.key]?.isPreviousChallenge;
              return entry.value.isPreviousChallenge != oldChallenge;
            });

            if (correctedDiscipleIds.isEmpty && !hasChallengeUpdates) {
              // Idempotency: no changes were actually made
              return AttendanceSaveResult.success();
            }

            // Preserve correction history while allowing follow-up-only updates.
            attendanceModel = attendanceModel.copyWith(
              attendanceCorrections: [
                ...existing.attendanceCorrections,
                ...newCorrections,
              ],
            );
          }
        }

        // Safeguard 7: Mentor Ownership Validation
        debugPrint('Reading elijah_families/${attendanceModel.familyId}');
        final familyDocRef = _firestore
            .collection('elijah_families')
            .doc(attendanceModel.familyId);
        final familySnapshot = await transaction.get(familyDocRef);
        debugPrint('Exists: ${familySnapshot.exists}');

        if (!familySnapshot.exists) {
          debugPrint('Validation failed: Elijah Family not found');
          return AttendanceSaveResult.error('Elijah Family not found');
        }
        final familyData = familySnapshot.data()!;
        final dbMentorId = familyData['mentorId'] as String? ?? 'null';
        if (dbMentorId != currentMentorUid) {
          debugPrint(
              'Validation failed: Mentor does not own this family (db: $dbMentorId, current: $currentMentorUid)');
          return AttendanceSaveResult.error(
              'Mentor does not own this family (db: $dbMentorId, current: $currentMentorUid)');
        }

        if (isSpecialSession) {
          final requestSnapshot = await transaction.get(
            _firestore
                .collection('special_session_requests')
                .doc(specialSessionRequestId),
          );
          final requestData = requestSnapshot.data();
          if (!requestSnapshot.exists ||
              requestData?['status'] != 'started' ||
              requestData?['familyId'] != attendanceModel.familyId ||
              requestData?['lessonId'] != attendanceModel.lessonId ||
              requestData?['week'] != attendanceModel.week ||
              requestData?['day'] != attendanceModel.day ||
              requestData?['discipleId'] != specialSessionDiscipleId) {
            return AttendanceSaveResult.error(
              'This special-session request is not active for this disciple and lesson.',
            );
          }
        }

        // Safeguard 2: Stale Lesson Protection
        debugPrint('Reading family_active_lessons/${attendanceModel.familyId}');
        final activeLessonRef = _firestore
            .collection('family_active_lessons')
            .doc(attendanceModel.familyId);
        final activeLessonSnapshot = await transaction.get(activeLessonRef);
        debugPrint('Exists: ${activeLessonSnapshot.exists}');
        if (activeLessonSnapshot.exists && !isSpecialSession) {
          final activeLesson =
              FamilyActiveLessonModel.fromMap(activeLessonSnapshot.data()!);
          if (activeLesson.lessonId != attendanceModel.lessonId ||
              activeLesson.week != attendanceModel.week ||
              activeLesson.day != attendanceModel.day) {
            debugPrint('Validation failed: Stale lesson protection triggered.');
            return AttendanceSaveResult.error(
                'This lesson does not match the active family lesson');
          }
        }

        if (isSpecialSession && docSnapshot.exists) {
          final existing = FamilyAttendanceModel.fromFirestore(docSnapshot);
          attendanceModel = attendanceModel.copyWith(
            records: {
              ...existing.records,
              ...attendanceModel.records,
            },
          );
        }

        final discipleFirebaseUids = <String>[];
        for (final discipleId in attendanceModel.records.keys) {
          final discipleSnapshot = await transaction.get(
            _firestore.collection('users').doc(discipleId),
          );
          final firebaseUid =
              discipleSnapshot.data()?['firebaseUid'] as String?;
          if (firebaseUid != null && firebaseUid.isNotEmpty) {
            discipleFirebaseUids.add(firebaseUid);
          }
        }

        final existingData = docSnapshot.data();
        final lessonAlreadyCompleted = existingData?['lessonCompleted'] == true;
        if (!isSpecialSession &&
            lessonAlreadyCompleted &&
            isCorrection &&
            correctedDiscipleIds.isNotEmpty &&
            userProgressRepository != null) {
          await userProgressRepository.completeCorrectedAttendance(
            transaction,
            attendanceModel.familyId,
            attendanceModel.lessonId,
            attendanceModel.week,
            attendanceModel.day,
            correctedDiscipleIds,
            currentMentorUid,
            docId,
          );
        }

        // Phase 3: FINAL WRITE
        debugPrint('Saving Attendance Document: $docId');
        final attendanceData = attendanceModel.toFirestore();
        attendanceData['discipleFirebaseUids'] = discipleFirebaseUids;
        if (existingData?['lessonCompleted'] == true) {
          attendanceData['lessonCompleted'] = true;
          attendanceData['lessonCompletedAt'] =
              existingData?['lessonCompletedAt'];
        }
        transaction.set(docRef, attendanceData);
        debugPrint('Attendance Saved to transaction queue');

        debugPrint('Transaction Completed Successfully');
        return AttendanceSaveResult.success();
      });

      return result;
    } catch (e, stack) {
      debugPrint('===== TRANSACTION FAILED =====');
      debugPrint('Type: ${e.runtimeType}');
      debugPrint('Error: $e');
      debugPrintStack(stackTrace: stack);
      rethrow;
    }
  }

  /// Legacy methods can be migrated or left if still needed by other parts of the app.
  /// Getting attendance history for a disciple:
  Future<List<FamilyAttendanceModel>> getDiscipleAttendanceHistory(
      String discipleId) async {
    // This requires a different query strategy now since attendance is family-based.
    // Assuming we need this in the future, we would query by 'records.$discipleId'.
    return [];
  }
}

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository();
});

final familyAttendanceStreamProvider = StreamProvider.family<
    FamilyAttendanceModel?,
    ({String familyId, String lessonId, int week, int day})>((ref, args) {
  final repo = ref.watch(attendanceRepositoryProvider);
  return repo.watchAttendance(
    familyId: args.familyId,
    lessonId: args.lessonId,
    week: args.week,
    day: args.day,
  );
});
