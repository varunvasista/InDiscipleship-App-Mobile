import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';
import 'package:indiscipleship/features/user_progress/data/models/lesson_completion_result.dart';
import 'package:indiscipleship/features/user_progress/data/models/prepared_progress_update.dart';
import '../../../dashboard/data/models/journey_model.dart';

abstract class UserProgressRepository {
  Future<UserProgressModel> getCurrentProgress(String uid);
  Future<LessonCompletionResult> markLessonComplete({
    required String uid,
    required int week,
    required int day,
    required String lessonId,
    required int timeSpent,
    bool isMentorControlled = false,
  });
  Future<void> updateCurrentWeekDay(String uid, int week, int day,
      {bool isMentorControlled = false});
  Future<void> updateCurrentStage(String uid, String stage,
      {bool isMentorControlled = false});
  Future<JourneyModel?> resumeCurrentLesson(String uid);
  Stream<UserProgressModel> watchUserProgress(String uid);
  Stream<LessonProgressModel?> watchLessonProgress(
      String uid, String lessonId, String journeyType);
  Future<LessonCompletionResult> completeStage({
    required String uid,
    required String lessonId,
    required LessonStage stage,
    required int week,
    required int day,
    required String journeyType,
    bool isMentorControlled = false,
  });

  Future<PreparedProgressUpdate?> prepareMentorProgress(
    Transaction transaction,
    String discipleUid,
    String lessonId,
    int week,
    int day,
    String attendanceFamilyId, {
    bool forceRecalculate = false,
    bool isPresent = true,
    bool preserveCurrentProgress = false,
    int? minimumCurrentLessonIndex,
    bool allowMentorPromotion = true,
    required String mentorUid,
    required String attendanceDocId,
  });

  void applyMentorProgress(
      Transaction transaction, PreparedProgressUpdate prepared);

  Future<void> completeMentorLedLesson({
    required String familyId,
    required String mentorUid,
    required String lessonId,
    required int week,
    required int day,
    String? targetDiscipleId,
  });

  Future<void> syncDiscipleToFamilyActiveLesson({
    required String familyId,
    required String discipleId,
    required String completedLessonId,
  });
  Stream<Set<String>> watchCompletedLessonIds(String discipleId);
  Future<void> reconcileProgressToNextIncompleteLesson({
    required String familyId,
    required String discipleId,
  });

  Future<void> completeCorrectedAttendance(
    Transaction transaction,
    String familyId,
    String lessonId,
    int week,
    int day,
    List<String> correctedDiscipleIds,
    String mentorUid,
    String attendanceDocId,
  );

  Future<void> saveLessonResponseDraft({
    required String uid,
    required String lessonId,
    required String journeyType,
    List<String>? connectAnswers,
    List<String>? discoverAnswers,
    List<String>? challengeAnswers,
    String? challengeResponse,
  });

  Future<void> submitLessonResponses({
    required String uid,
    required String lessonId,
    required String journeyType,
  });
}

enum StreakAction { increment, reset, keep }

class _AttendancePromotionCheck {
  final Map<String, bool> eligible;
  final List<
          ({DocumentReference<Object?> reference, Map<String, dynamic> data})>
      backfillWrites;

  const _AttendancePromotionCheck({
    required this.eligible,
    required this.backfillWrites,
  });
}

class UserProgressRepositoryImpl implements UserProgressRepository {
  final FirebaseFirestore _firestore;

  UserProgressRepositoryImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  StreakAction _calculateStreakAction(DateTime? lastCompletedAt, DateTime now) {
    if (lastCompletedAt == null) {
      return StreakAction.reset;
    }

    final lastDate = DateTime(
      lastCompletedAt.year,
      lastCompletedAt.month,
      lastCompletedAt.day,
    );
    final todayDate = DateTime(now.year, now.month, now.day);

    if (todayDate.isBefore(lastDate) || todayDate.isAtSameMomentAs(lastDate)) {
      return StreakAction.keep;
    }

    int missedWeekdays = 0;
    DateTime checkDate =
        DateTime(lastDate.year, lastDate.month, lastDate.day + 1);
    while (checkDate.isBefore(todayDate)) {
      if (checkDate.weekday >= DateTime.monday &&
          checkDate.weekday <= DateTime.friday) {
        missedWeekdays++;
      }
      checkDate = DateTime(checkDate.year, checkDate.month, checkDate.day + 1);
    }

    if (missedWeekdays > 0) {
      return StreakAction.reset;
    } else {
      return StreakAction.increment;
    }
  }

  CollectionReference get _progressCollection =>
      _firestore.collection('user_progress');
  CollectionReference get _usersCollection => _firestore.collection('users');
  CollectionReference get _journeysCollection =>
      _firestore.collection('journeys');

  @override
  Future<UserProgressModel> getCurrentProgress(String uid) async {
    final docRef = _progressCollection.doc(uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      String journeyType = 'without_mentor';
      try {
        final userDoc = await _usersCollection.doc(uid).get();
        if (userDoc.exists) {
          final data = userDoc.data() as Map<String, dynamic>? ?? {};
          journeyType = data['journeyType'] as String? ?? 'without_mentor';
        }
      } catch (_) {}

      final initialProgress = UserProgressModel(
        uid: uid,
        journeyType: journeyType,
        currentWeek: 1,
        currentDay: 1,
        currentLessonId: 'week01_day01',
        completedLessons: 0,
        completedWeeks: 0,
        completionPercentage: 0.0,
        dayStreak: 0,
        lastCompletedDate: null,
        lastCompletedAt: null,
        totalMinutesSpent: 0,
        programCompleted: false,
        programCompletedAt: null,
        startedAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final docData = initialProgress.toFirestore();
      docData['startedAt'] = FieldValue.serverTimestamp();
      await docRef.set(docData);

      final freshDoc = await docRef.get();
      return UserProgressModel.fromFirestore(freshDoc);
    }

    return UserProgressModel.fromFirestore(doc);
  }

  @override
  Future<LessonCompletionResult> markLessonComplete({
    required String uid,
    required int week,
    required int day,
    required String lessonId,
    required int timeSpent,
    bool isMentorControlled = false,
  }) async {
    if (isMentorControlled) {
      return const LessonCompletionResult(
          lessonCompleted: false,
          justGraduated: false,
          progressSuppressed: true);
    }

    if (lessonId.isEmpty) {
      lessonId = 'week01_day01';
    }
    final summaryRef = _progressCollection.doc(uid);
    final lessonRef = summaryRef.collection('completed_lessons').doc(lessonId);

    return _firestore.runTransaction((transaction) async {
      final lessonSnapshot = await transaction.get(lessonRef);
      if (lessonSnapshot.exists) {
        return LessonCompletionResult(
            lessonCompleted: true, justGraduated: false);
      }

      final summarySnapshot = await transaction.get(summaryRef);
      UserProgressModel current;
      if (!summarySnapshot.exists) {
        String journeyType = 'without_mentor';
        try {
          final userDoc = await _usersCollection.doc(uid).get();
          if (userDoc.exists) {
            final data = userDoc.data() as Map<String, dynamic>? ?? {};
            journeyType = data['journeyType'] as String? ?? 'without_mentor';
          }
        } catch (_) {}

        current = UserProgressModel(
          uid: uid,
          journeyType: journeyType,
          currentWeek: 1,
          currentDay: 1,
          currentLessonId: 'week01_day01',
          completedLessons: 0,
          completedWeeks: 0,
          completionPercentage: 0.0,
          dayStreak: 0,
          totalMinutesSpent: 0,
          programCompleted: false,
        );
      } else {
        current = UserProgressModel.fromFirestore(summarySnapshot);
      }

      final nextCompletedCount = current.completedLessons + 1;
      final nextMinutesSpent = current.totalMinutesSpent + timeSpent;

      final now = DateTime.now();
      final todayStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      int nextWeek = week;
      int nextDay = day;
      String nextLessonId = lessonId;
      int nextCompletedWeeks = current.completedWeeks;
      bool nextProgramCompleted = current.programCompleted;

      bool justGraduated = false;

      if (week == 12 && day == 5) {
        nextProgramCompleted = true;
        nextCompletedWeeks = 12;
        justGraduated = true;

        final userDocRef = _firestore.collection('users').doc(uid);
        transaction.update(userDocRef, {
          'userType': 'mentor',
          'role': 'mentor',
          'hasCompletedJourney': true,
          'mentorAvailable': false,
          'mentorProfileCompleted': false,
          'disciplesMentored': 0,
          'familiesConnected': 0,
          'activeDisciplesCount': 0,
          'activeFamiliesCount': 0,
          'mentorRating': 0.0,
          'currentDiscipleCount': 0,
          'maxDiscipleCapacity': 12,
          'mentorJoinedAt': FieldValue.serverTimestamp(),
        });
      } else if (day == 5) {
        nextWeek = week + 1;
        nextDay = 1;
        nextCompletedWeeks = week;
        nextLessonId = 'week${nextWeek.toString().padLeft(2, '0')}_day01';
      } else {
        nextDay = day + 1;
        nextLessonId =
            'week${week.toString().padLeft(2, '0')}_day${nextDay.toString().padLeft(2, '0')}';
      }

      final completionData = {
        'week': week,
        'day': day,
        'lessonId': lessonId,
        'completedAt': FieldValue.serverTimestamp(),
        'timeSpent': timeSpent,
      };
      transaction.set(lessonRef, completionData);

      final summaryUpdates = {
        'currentWeek': nextWeek,
        'currentDay': nextDay,
        'currentLessonId': nextLessonId,
        'completedLessons': nextCompletedCount,
        'totalLessonsCompleted': nextCompletedCount,
        'completedWeeks': nextCompletedWeeks,
        'completionPercentage': nextCompletedCount / 60.0,
        'programProgress': nextCompletedCount / 60.0,
        'lastCompletedDate': todayStr,
        'lastCompletedAt': FieldValue.serverTimestamp(),
        'totalMinutesSpent': nextMinutesSpent,
        'programCompleted': nextProgramCompleted,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (nextProgramCompleted) {
        summaryUpdates['programCompletedAt'] = FieldValue.serverTimestamp();
      }

      transaction.set(summaryRef, summaryUpdates, SetOptions(merge: true));

      return LessonCompletionResult(
        lessonCompleted: true,
        justGraduated: justGraduated,
      );
    });
  }

  @override
  Future<void> updateCurrentWeekDay(String uid, int week, int day,
      {bool isMentorControlled = false}) async {
    if (isMentorControlled) return;
    final padW = week.toString().padLeft(2, '0');
    final padD = day.toString().padLeft(2, '0');
    await _progressCollection.doc(uid).set({
      'currentWeek': week,
      'currentDay': day,
      'currentLessonId': 'week${padW}_day$padD',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> updateCurrentStage(String uid, String stage,
      {bool isMentorControlled = false}) async {
    if (isMentorControlled) return;
    // Kept for backward compatibility but routes stage updates to lesson subcollections in completeStage
  }

  @override
  Future<JourneyModel?> resumeCurrentLesson(String uid) async {
    final progress = await getCurrentProgress(uid);
    final docId = '${progress.currentWeek}_${progress.currentDay}';
    final doc = await _journeysCollection.doc(docId).get();
    if (doc.exists) {
      return JourneyModel.fromFirestore(doc);
    }
    return null;
  }

  @override
  Stream<UserProgressModel> watchUserProgress(String uid) {
    return _progressCollection.doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return UserProgressModel(
          uid: uid,
          journeyType: 'without_mentor',
          currentWeek: 1,
          currentDay: 1,
          currentLessonId: 'week01_day01',
          completedLessons: 0,
          completedWeeks: 0,
          completionPercentage: 0.0,
          dayStreak: 0,
          totalMinutesSpent: 0,
          programCompleted: false,
        );
      }
      return UserProgressModel.fromFirestore(snapshot);
    });
  }

  @override
  Stream<LessonProgressModel?> watchLessonProgress(
      String uid, String lessonId, String journeyType) {
    final hasMentor = journeyType == 'with_mentor';
    final totalStages = hasMentor ? 6 : 5;
    final defaultStage =
        hasMentor ? LessonStage.preCheckin : LessonStage.checkIn;

    return _progressCollection
        .doc(uid)
        .collection('lesson_progress')
        .doc(lessonId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) {
        final Map<LessonStage, bool> initialStages = {};
        for (final s in LessonStage.values) {
          initialStages[s] = false;
        }
        return LessonProgressModel(
          lessonId: lessonId,
          week:
              int.tryParse(lessonId.split('_').first.replaceAll('week', '')) ??
                  1,
          day:
              int.tryParse(lessonId.split('_').last.replaceAll('day', '')) ?? 1,
          version: 1,
          currentStage: defaultStage,
          completedStages: 0,
          totalStages: totalStages,
          stages: initialStages,
        );
      }
      return LessonProgressModel.fromFirestore(
          snapshot, totalStages, defaultStage);
    });
  }

  @override
  Future<LessonCompletionResult> completeStage({
    required String uid,
    required String lessonId,
    required LessonStage stage,
    required int week,
    required int day,
    required String journeyType,
    bool isMentorControlled = false,
  }) async {
    if (isMentorControlled) {
      return const LessonCompletionResult(
          lessonCompleted: false,
          justGraduated: false,
          progressSuppressed: true);
    }
    if (lessonId.isEmpty) {
      lessonId = 'week01_day01';
    }
    final summaryRef = _progressCollection.doc(uid);
    final lessonProgressRef =
        summaryRef.collection('lesson_progress').doc(lessonId);

    final hasMentor = journeyType == 'with_mentor';
    final totalStages = hasMentor ? 6 : 5;
    final defaultStage =
        hasMentor ? LessonStage.preCheckin : LessonStage.checkIn;

    return _firestore.runTransaction((transaction) async {
      final summarySnapshot = await transaction.get(summaryRef);
      UserProgressModel currentSummary;

      if (!summarySnapshot.exists) {
        currentSummary = UserProgressModel(
          uid: uid,
          journeyType: journeyType,
          currentWeek: week,
          currentDay: day,
          currentLessonId: lessonId,
          completedLessons: 0,
          completedWeeks: 0,
          completionPercentage: 0.0,
          dayStreak: 0,
          totalMinutesSpent: 0,
          programCompleted: false,
        );
        transaction.set(summaryRef, currentSummary.toFirestore());
      } else {
        currentSummary = UserProgressModel.fromFirestore(summarySnapshot);
      }

      final lessonProgressSnapshot = await transaction.get(lessonProgressRef);
      LessonProgressModel progress;
      if (!lessonProgressSnapshot.exists) {
        final Map<LessonStage, bool> initialStages = {};
        for (final s in LessonStage.values) {
          initialStages[s] = false;
        }
        progress = LessonProgressModel(
          lessonId: lessonId,
          week: week,
          day: day,
          version: 1,
          currentStage: defaultStage,
          completedStages: 0,
          totalStages: totalStages,
          stages: initialStages,
        );
      } else {
        progress = LessonProgressModel.fromFirestore(
            lessonProgressSnapshot, totalStages, defaultStage);
      }

      if (progress.stages[stage] == true) {
        return const LessonCompletionResult(
          lessonCompleted: false,
          justGraduated: false,
        );
      }

      // Safeguard against out-of-order completions
      // This prevents UI routing bugs from corrupting future lessons
      if (progress.currentStage != stage) {
        return const LessonCompletionResult(
          lessonCompleted: false,
          justGraduated: false,
        );
      }

      final newStages = Map<LessonStage, bool>.from(progress.stages);
      newStages[stage] = true;

      final newCompletedStages = progress.completedStages + 1;

      LessonStage nextStage = progress.currentStage;
      if (hasMentor) {
        if (stage == LessonStage.preCheckin) {
          nextStage = LessonStage.checkIn;
        } else if (stage == LessonStage.checkIn) {
          nextStage = LessonStage.connect;
        } else if (stage == LessonStage.connect) {
          nextStage = LessonStage.discover;
        } else if (stage == LessonStage.discover) {
          nextStage = LessonStage.challenge;
        } else if (stage == LessonStage.challenge) {
          nextStage = LessonStage.stillThirsty;
        }
      } else {
        if (stage == LessonStage.checkIn) {
          nextStage = LessonStage.connect;
        } else if (stage == LessonStage.connect) {
          nextStage = LessonStage.discover;
        } else if (stage == LessonStage.discover) {
          nextStage = LessonStage.challenge;
        } else if (stage == LessonStage.challenge) {
          nextStage = LessonStage.stillThirsty;
        }
      }

      final isFinished = newCompletedStages >= totalStages;

      final updatedLessonProgress = progress.copyWith(
        completedStages: newCompletedStages,
        currentStage: nextStage,
        stages: newStages,
        completed: isFinished,
        completedAt: isFinished ? DateTime.now() : null,
        completionSource: isFinished ? 'self' : null,
        completedBy: isFinished ? uid : null,
        submitted: isFinished ? true : progress.submitted,
        submittedAt: isFinished ? DateTime.now() : progress.submittedAt,
      );

      transaction.set(lessonProgressRef, updatedLessonProgress.toFirestore(),
          SetOptions(merge: true));

      bool justGraduated = false;

      if (isFinished) {
        justGraduated = _applyLessonCompletionUpdates(
          transaction,
          uid,
          lessonId,
          week,
          day,
          currentSummary,
          updatedLessonProgress,
          completionSource: 'self',
          completedBy: uid,
        );
      } else {
        transaction.set(
            summaryRef,
            {
              'updatedAt': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true));
      }

      return LessonCompletionResult(
        lessonCompleted: isFinished,
        justGraduated: justGraduated,
      );
    });
  }

  bool _applyLessonCompletionUpdates(
    Transaction transaction,
    String uid,
    String lessonId,
    int week,
    int day,
    UserProgressModel currentSummary,
    LessonProgressModel progress, {
    required String completionSource,
    required String completedBy,
    String? attendanceId,
  }) {
    try {
      debugPrint("_applyLessonCompletionUpdates STARTED");
      final nextCompletedCount = currentSummary.completedLessons + 1;

      final now = DateTime.now();
      final todayStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      int nextWeek = week;
      int nextDay = day;
      String nextLessonId = lessonId;
      int nextCompletedWeeks = currentSummary.completedWeeks;
      bool nextProgramCompleted = currentSummary.programCompleted;

      bool justGraduated = false;

      if (week == 12 && day == 5) {
        nextProgramCompleted = true;
        nextCompletedWeeks = 12;
        justGraduated = true;

        final userDocRef = _firestore.collection('users').doc(uid);
        transaction.update(userDocRef, {
          'userType': 'mentor',
          'role': 'mentor',
          'hasCompletedJourney': true,
          'mentorAvailable': false,
          'mentorProfileCompleted': false,
          'disciplesMentored': 0,
          'familiesConnected': 0,
          'activeDisciplesCount': 0,
          'activeFamiliesCount': 0,
          'mentorRating': 0.0,
          'currentDiscipleCount': 0,
          'maxDiscipleCapacity': 12,
          'mentorJoinedAt': FieldValue.serverTimestamp(),
        });
      } else if (day == 5) {
        nextWeek = week + 1;
        nextDay = 1;
        nextCompletedWeeks = week;
        nextLessonId = 'week${nextWeek.toString().padLeft(2, '0')}_day01';
      } else {
        nextDay = day + 1;
        nextLessonId =
            'week${week.toString().padLeft(2, '0')}_day${nextDay.toString().padLeft(2, '0')}';
      }

      final streakAction = currentSummary.completedLessons == 0
          ? StreakAction.reset
          : _calculateStreakAction(currentSummary.lastCompletedAt, now);
      int nextDayStreak = currentSummary.dayStreak;
      if (streakAction == StreakAction.increment) {
        nextDayStreak = currentSummary.dayStreak + 1;
      } else if (streakAction == StreakAction.reset) {
        nextDayStreak = 1;
      }

      final summaryUpdates = {
        'currentWeek': nextWeek,
        'currentDay': nextDay,
        'currentLessonId': nextLessonId,
        'completedLessons': nextCompletedCount,
        'totalLessonsCompleted': nextCompletedCount,
        'completedWeeks': nextCompletedWeeks,
        'completionPercentage': nextCompletedCount / 60.0,
        'programProgress': nextCompletedCount / 60.0,
        'dayStreak': nextDayStreak,
        'lastCompletedDate': todayStr,
        'lastCompletedAt': FieldValue.serverTimestamp(),
        'lastActiveAt': FieldValue.serverTimestamp(),
        'programCompleted': nextProgramCompleted,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (nextProgramCompleted) {
        summaryUpdates['programCompletedAt'] = FieldValue.serverTimestamp();
      }

      final summaryRef = _progressCollection.doc(uid);
      transaction.set(summaryRef, summaryUpdates, SetOptions(merge: true));

      final userDocRef = _usersCollection.doc(uid);
      transaction.set(
          userDocRef,
          {
            'currentWeek': nextWeek,
            'currentDay': nextDay,
            'completedWeeks': nextCompletedWeeks,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true));

      final historicalCompletionRef =
          summaryRef.collection('completed_lessons').doc(lessonId);
      transaction.set(historicalCompletionRef, {
        'week': week,
        'day': day,
        'lessonId': lessonId,
        'completedAt': FieldValue.serverTimestamp(),
        'timeSpent': 15,
        'completionSource': completionSource,
        'completedBy': completedBy,
        if (attendanceId != null) 'attendanceId': attendanceId,
      });

      debugPrint("_applyLessonCompletionUpdates COMPLETE");
      return justGraduated;
    } catch (e, stack) {
      debugPrint("_applyLessonCompletionUpdates FAILED");
      debugPrint("$e");
      debugPrintStack(stackTrace: stack);
      rethrow;
    }
  }

  @override
  Future<PreparedProgressUpdate?> prepareMentorProgress(
    Transaction transaction,
    String discipleUid,
    String lessonId,
    int week,
    int day,
    String attendanceFamilyId, {
    bool forceRecalculate = false,
    bool isPresent = true,
    bool preserveCurrentProgress = false,
    int? minimumCurrentLessonIndex,
    bool allowMentorPromotion = true,
    required String mentorUid,
    required String attendanceDocId,
  }) async {
    final mentorDoc = await transaction.get(_usersCollection.doc(mentorUid));
    final discipleDoc =
        await transaction.get(_usersCollection.doc(discipleUid));

    // Safeguard 1: Strict Definition
    if (!mentorDoc.exists || !discipleDoc.exists) {
      return null;
    }

    final discipleData = discipleDoc.data() as Map<String, dynamic>? ?? {};
    final bool mentorConnected = discipleData['mentorConnected'] == true;
    final String? discipleFamilyId = discipleData['elijahFamilyId'] as String?;

    if (!mentorConnected ||
        discipleFamilyId == null ||
        discipleFamilyId.isEmpty) {
      return null;
    }

    // Safeguard 6: Family Integrity
    if (discipleFamilyId != attendanceFamilyId) {
      return null;
    }

    final summaryRef = _progressCollection.doc(discipleUid);
    final lessonProgressRef =
        summaryRef.collection('lesson_progress').doc(lessonId);
    final lessonProgressSnapshot = await transaction.get(lessonProgressRef);

    LessonProgressModel? progress;
    if (lessonProgressSnapshot.exists) {
      progress = LessonProgressModel.fromFirestore(
          lessonProgressSnapshot, 6, LessonStage.preCheckin);
    }

    // Safeguard 3: Idempotency
    if (progress != null &&
        progress.completed &&
        !forceRecalculate &&
        !preserveCurrentProgress) {
      return null; // Already completed, skip
    }

    if (forceRecalculate) {
      if (!isPresent) {
        // Progress Rollback Consistency
        final summarySnapshot = await transaction.get(summaryRef);
        if (!summarySnapshot.exists) return null;

        final currentSummary = UserProgressModel.fromFirestore(summarySnapshot);

        final targetLessonIndex = (week - 1) * 5 + day;
        final currentLessonIndex =
            (currentSummary.currentWeek - 1) * 5 + currentSummary.currentDay;

        if (currentLessonIndex > targetLessonIndex) {
          final rollbackCount = currentLessonIndex - targetLessonIndex;
          final newCompletedLessons =
              currentSummary.completedLessons - rollbackCount;

          Map<String, dynamic>? updatedLessonProgress;
          if (progress != null) {
            final updatedProgress = progress.copyWith(
              completed: false,
              completedAt: null,
              currentStage: LessonStage.preCheckin,
              completedStages: 0,
              stages: {
                for (var s in LessonStage.values) s: false,
              },
              completionSource: 'mentor_correction',
              completedBy: mentorUid,
              attendanceId: attendanceDocId,
            );
            updatedLessonProgress = updatedProgress.toFirestore();
          }

          final summaryUpdates = {
            'currentWeek': week,
            'currentDay': day,
            'currentLessonId': lessonId,
            'completedLessons':
                newCompletedLessons > 0 ? newCompletedLessons : 0,
            'totalLessonsCompleted':
                newCompletedLessons > 0 ? newCompletedLessons : 0,
            'completionPercentage':
                (newCompletedLessons > 0 ? newCompletedLessons : 0) / 60.0,
            'programProgress':
                (newCompletedLessons > 0 ? newCompletedLessons : 0) / 60.0,
            'updatedAt': FieldValue.serverTimestamp(),
          };

          final userDocUpdates = {
            'currentWeek': week,
            'currentDay': day,
            'updatedAt': FieldValue.serverTimestamp(),
          };

          return PreparedProgressUpdate(
            discipleUid: discipleUid,
            lessonId: lessonId,
            week: week,
            day: day,
            familyId: attendanceFamilyId,
            mentorUid: mentorUid,
            attendanceDocId: attendanceDocId,
            completionSource: 'mentor_correction',
            isPresent: false,
            forceRecalculate: true,
            isRollback: true,
            lessonProgressUpdate: updatedLessonProgress,
            summaryUpdates: summaryUpdates,
            userDocUpdates: userDocUpdates,
          );
        }
        return null;
      }
    }

    if (isPresent) {
      final summarySnapshot = await transaction.get(summaryRef);
      UserProgressModel currentSummary;

      Map<String, dynamic>? initialSummaryData;
      if (!summarySnapshot.exists) {
        currentSummary = UserProgressModel(
          uid: discipleUid,
          journeyType: 'with_mentor',
          currentWeek: week,
          currentDay: day,
          currentLessonId: lessonId,
          completedLessons: 0,
          completedWeeks: 0,
          completionPercentage: 0.0,
          dayStreak: 0,
          totalMinutesSpent: 0,
          programCompleted: false,
        );
        initialSummaryData = currentSummary.toFirestore();
      } else {
        currentSummary = UserProgressModel.fromFirestore(summarySnapshot);
      }

      if (progress != null &&
          progress.completed &&
          !forceRecalculate &&
          preserveCurrentProgress) {
        final currentLessonIndex =
            (currentSummary.currentWeek - 1) * 5 + currentSummary.currentDay;
        final progressBaselineIndex = minimumCurrentLessonIndex == null
            ? currentLessonIndex
            : currentLessonIndex > minimumCurrentLessonIndex
                ? currentLessonIndex
                : minimumCurrentLessonIndex;
        final nextIncompleteLesson = await _findNextIncompleteLesson(
          transaction,
          discipleUid,
          progressBaselineIndex,
        );
        if (nextIncompleteLesson == null) return null;

        final nextIndex =
            (nextIncompleteLesson.week - 1) * 5 + nextIncompleteLesson.day;
        if (nextIndex <= currentLessonIndex) return null;

        final pointerUpdates = <String, dynamic>{
          ...(initialSummaryData ??
              summarySnapshot.data() as Map<String, dynamic>? ??
              const <String, dynamic>{}),
          'currentWeek': nextIncompleteLesson.week,
          'currentDay': nextIncompleteLesson.day,
          'currentLessonId': nextIncompleteLesson.lessonId,
          'updatedAt': FieldValue.serverTimestamp(),
        };
        return PreparedProgressUpdate(
          discipleUid: discipleUid,
          lessonId: lessonId,
          week: week,
          day: day,
          familyId: attendanceFamilyId,
          mentorUid: mentorUid,
          attendanceDocId: attendanceDocId,
          completionSource: 'mentor_attendance',
          isPresent: true,
          forceRecalculate: false,
          lessonProgressUpdate: null,
          summaryUpdates: pointerUpdates,
          userDocUpdates: {
            'currentWeek': nextIncompleteLesson.week,
            'currentDay': nextIncompleteLesson.day,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          historicalCompletionUpdate: null,
          historicalCompletionRefId: null,
          justGraduated: false,
        );
      }

      final Map<LessonStage, bool> allStages = {};
      for (final s in LessonStage.values) {
        allStages[s] = true;
      }

      final completionSourceStr =
          forceRecalculate ? 'mentor_correction' : 'mentor_attendance';

      final updatedProgress = (progress ??
              LessonProgressModel(
                lessonId: lessonId,
                week: week,
                day: day,
                version: 1,
                currentStage: LessonStage.preCheckin,
                completedStages: 0,
                totalStages: 6,
                stages: {},
              ))
          .copyWith(
        completed: true,
        completedAt: DateTime.now(),
        currentStage: LessonStage.stillThirsty,
        completedStages: 6,
        stages: allStages,
        completionSource: completionSourceStr,
        completedBy: mentorUid,
        attendanceId: attendanceDocId,
      );

      final calcResult = _calculateLessonCompletionUpdates(
        discipleUid,
        lessonId,
        week,
        day,
        currentSummary,
        updatedProgress,
        completionSource: completionSourceStr,
        completedBy: mentorUid,
        attendanceId: attendanceDocId,
      );

      final mergedSummaryUpdates = {
        if (initialSummaryData != null) ...initialSummaryData,
        ...calcResult['summaryUpdates'] as Map<String, dynamic>,
      };
      final currentLessonIndex =
          (currentSummary.currentWeek - 1) * 5 + currentSummary.currentDay;
      final targetLessonIndex = (week - 1) * 5 + day;
      final progressBaselineIndex = minimumCurrentLessonIndex == null
          ? currentLessonIndex
          : currentLessonIndex > minimumCurrentLessonIndex
              ? currentLessonIndex
              : minimumCurrentLessonIndex;
      final preserveAhead =
          preserveCurrentProgress && progressBaselineIndex > targetLessonIndex;
      final nextIncompleteLesson = await _findNextIncompleteLesson(
        transaction,
        discipleUid,
        preserveAhead ? progressBaselineIndex : targetLessonIndex + 1,
      );

      Map<String, dynamic>? summaryUpdates =
          preserveAhead ? null : mergedSummaryUpdates;
      Map<String, dynamic>? userDocUpdates = preserveAhead
          ? null
          : calcResult['userDocUpdates'] as Map<String, dynamic>;
      if (nextIncompleteLesson != null) {
        final nextIndex =
            (nextIncompleteLesson.week - 1) * 5 + nextIncompleteLesson.day;
        final expectedIndex =
            preserveAhead ? progressBaselineIndex : targetLessonIndex + 1;
        if (nextIndex != expectedIndex ||
            (preserveAhead && progressBaselineIndex > currentLessonIndex)) {
          summaryUpdates = {
            if (preserveAhead)
              ...(summarySnapshot.data() as Map<String, dynamic>? ??
                  const <String, dynamic>{}),
            ...?summaryUpdates,
            'currentWeek': nextIncompleteLesson.week,
            'currentDay': nextIncompleteLesson.day,
            'currentLessonId': nextIncompleteLesson.lessonId,
            'updatedAt': FieldValue.serverTimestamp(),
          };
          userDocUpdates = {
            ...?userDocUpdates,
            'currentWeek': nextIncompleteLesson.week,
            'currentDay': nextIncompleteLesson.day,
            'updatedAt': FieldValue.serverTimestamp(),
          };
        }
      }

      return PreparedProgressUpdate(
        discipleUid: discipleUid,
        lessonId: lessonId,
        week: week,
        day: day,
        familyId: attendanceFamilyId,
        mentorUid: mentorUid,
        attendanceDocId: attendanceDocId,
        completionSource: completionSourceStr,
        isPresent: true,
        forceRecalculate: forceRecalculate,
        lessonProgressUpdate: updatedProgress.toFirestore(),
        summaryUpdates: summaryUpdates,
        userDocUpdates: userDocUpdates,
        historicalCompletionUpdate:
            calcResult['historicalCompletionUpdate'] as Map<String, dynamic>,
        historicalCompletionRefId: lessonId,
        justGraduated: allowMentorPromotion &&
            !preserveAhead &&
            (calcResult['justGraduated'] as bool),
      );
    }
    return null;
  }

  Future<({int week, int day, String lessonId})?> _findNextIncompleteLesson(
    Transaction transaction,
    String discipleUid,
    int startIndex,
  ) async {
    for (var index = startIndex; index <= 60; index++) {
      final week = ((index - 1) ~/ 5) + 1;
      final day = ((index - 1) % 5) + 1;
      final lessonId =
          'week${week.toString().padLeft(2, '0')}_day${day.toString().padLeft(2, '0')}';
      final snapshot = await transaction.get(
        _progressCollection
            .doc(discipleUid)
            .collection('lesson_progress')
            .doc(lessonId),
      );
      if (snapshot.data()?['completed'] != true) {
        return (week: week, day: day, lessonId: lessonId);
      }
    }
    return null;
  }

  @override
  void applyMentorProgress(
      Transaction transaction, PreparedProgressUpdate prepared) {
    final summaryRef = _progressCollection.doc(prepared.discipleUid);
    final lessonProgressRef =
        summaryRef.collection('lesson_progress').doc(prepared.lessonId);
    final userDocRef = _usersCollection.doc(prepared.discipleUid);

    if (prepared.isRollback) {
      final historicalCompletionRef =
          summaryRef.collection('completed_lessons').doc(prepared.lessonId);
      transaction.delete(historicalCompletionRef);

      if (prepared.lessonProgressUpdate != null) {
        transaction.set(lessonProgressRef, prepared.lessonProgressUpdate!,
            SetOptions(merge: true));
      }

      if (prepared.summaryUpdates != null) {
        transaction.set(
            summaryRef, prepared.summaryUpdates!, SetOptions(merge: true));
      }

      if (prepared.userDocUpdates != null) {
        transaction.update(userDocRef, prepared.userDocUpdates!);
      }
      return;
    }

    // Normal Apply
    if (prepared.lessonProgressUpdate != null) {
      transaction.set(lessonProgressRef, prepared.lessonProgressUpdate!,
          SetOptions(merge: true));
    }

    if (prepared.summaryUpdates != null) {
      transaction.set(
          summaryRef, prepared.summaryUpdates!, SetOptions(merge: true));
    }

    if (prepared.userDocUpdates != null) {
      transaction.set(
          userDocRef, prepared.userDocUpdates!, SetOptions(merge: true));
    }

    if (prepared.historicalCompletionUpdate != null &&
        prepared.historicalCompletionRefId != null) {
      final historicalCompletionRef = summaryRef
          .collection('completed_lessons')
          .doc(prepared.historicalCompletionRefId);
      transaction.set(
          historicalCompletionRef, prepared.historicalCompletionUpdate!);
    }

    if (prepared.justGraduated) {
      transaction.update(userDocRef, {
        'userType': 'mentor',
        'role': 'mentor',
        'hasCompletedJourney': true,
        'mentorAvailable': false,
        'mentorProfileCompleted': false,
        'disciplesMentored': 0,
        'familiesConnected': 0,
        'activeDisciplesCount': 0,
        'activeFamiliesCount': 0,
        'mentorRating': 0.0,
        'currentDiscipleCount': 0,
        'maxDiscipleCapacity': 12,
        'mentorJoinedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Map<String, dynamic> _calculateLessonCompletionUpdates(
    String uid,
    String lessonId,
    int week,
    int day,
    UserProgressModel currentSummary,
    LessonProgressModel progress, {
    required String completionSource,
    required String completedBy,
    String? attendanceId,
  }) {
    final nextCompletedCount = currentSummary.completedLessons + 1;

    final now = DateTime.now();
    final todayStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    int nextWeek = week;
    int nextDay = day;
    String nextLessonId = lessonId;
    int nextCompletedWeeks = currentSummary.completedWeeks;
    bool nextProgramCompleted = currentSummary.programCompleted;

    bool justGraduated = false;

    if (week == 12 && day == 5) {
      nextProgramCompleted = true;
      nextCompletedWeeks = 12;
      justGraduated = true;
    } else if (day == 5) {
      nextWeek = week + 1;
      nextDay = 1;
      nextCompletedWeeks = week;
      nextLessonId = 'week${nextWeek.toString().padLeft(2, '0')}_day01';
    } else {
      nextDay = day + 1;
      nextLessonId =
          'week${week.toString().padLeft(2, '0')}_day${nextDay.toString().padLeft(2, '0')}';
    }

    final summaryUpdates = {
      'currentWeek': nextWeek,
      'currentDay': nextDay,
      'currentLessonId': nextLessonId,
      'completedLessons': nextCompletedCount,
      'totalLessonsCompleted': nextCompletedCount,
      'completedWeeks': nextCompletedWeeks,
      'completionPercentage': nextCompletedCount / 60.0,
      'programProgress': nextCompletedCount / 60.0,
      'lastCompletedDate': todayStr,
      'lastCompletedAt': FieldValue.serverTimestamp(),
      'programCompleted': nextProgramCompleted,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (nextProgramCompleted) {
      summaryUpdates['programCompletedAt'] = FieldValue.serverTimestamp();
    }

    final userDocUpdates = {
      'currentWeek': nextWeek,
      'currentDay': nextDay,
      'completedWeeks': nextCompletedWeeks,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    final historicalCompletionUpdate = {
      'week': week,
      'day': day,
      'lessonId': lessonId,
      'completedAt': FieldValue.serverTimestamp(),
      'timeSpent': 15,
      'completionSource': completionSource,
      'completedBy': completedBy,
      if (attendanceId != null) 'attendanceId': attendanceId,
    };

    return {
      'summaryUpdates': summaryUpdates,
      'userDocUpdates': userDocUpdates,
      'historicalCompletionUpdate': historicalCompletionUpdate,
      'justGraduated': justGraduated,
    };
  }

  @override
  Future<void> completeMentorLedLesson({
    required String familyId,
    required String mentorUid,
    required String lessonId,
    required int week,
    required int day,
    String? targetDiscipleId,
  }) async {
    final padW = week.toString().padLeft(2, '0');
    final padD = day.toString().padLeft(2, '0');
    final attendanceDocId = '${familyId}_${lessonId}_week${padW}_day$padD';

    final attendanceRef =
        _firestore.collection('attendance').doc(attendanceDocId);
    final familyActiveRef =
        _firestore.collection('family_active_lessons').doc(familyId);
    final isFinalLesson = week == 12 && day == 5;
    var shouldCheckPromotion = isFinalLesson;
    if (targetDiscipleId != null && !isFinalLesson) {
      final progressSnapshot =
          await _progressCollection.doc(targetDiscipleId).get();
      final progressData =
          progressSnapshot.data() as Map<String, dynamic>? ?? const {};
      final completedLessons =
          (progressData['completedLessons'] as num?)?.toInt() ?? 0;
      shouldCheckPromotion =
          progressData['programCompleted'] == true || completedLessons >= 60;
    }

    final attendanceById = <String, Map<String, dynamic>>{};
    if (shouldCheckPromotion) {
      final attendanceHistory = await _firestore
          .collection('attendance')
          .where('familyId', isEqualTo: familyId)
          .get();
      for (final snapshot in attendanceHistory.docs) {
        attendanceById[snapshot.id] = snapshot.data();
      }
    }

    await _firestore.runTransaction((transaction) async {
      final attendanceSnap = await transaction.get(attendanceRef);
      final familyActiveSnap = await transaction.get(familyActiveRef);

      if (!attendanceSnap.exists) {
        debugPrint('Attendance document not found for $attendanceDocId');
        return;
      }

      final attendanceData = attendanceSnap.data() as Map<String, dynamic>;
      final isSpecialSession = targetDiscipleId != null;
      if (!isSpecialSession && attendanceData['lessonCompleted'] == true) {
        debugPrint('Mentor-led lesson is already completed');
        return;
      }

      if (!isSpecialSession && familyActiveSnap.exists) {
        final familyData = familyActiveSnap.data() as Map<String, dynamic>;
        if (familyData['lessonId'] != lessonId) {
          debugPrint('Ignoring completion for a stale family lesson.');
          return;
        }
      }

      final records = attendanceData['records'] as Map<String, dynamic>? ?? {};
      if (shouldCheckPromotion) {
        attendanceById[attendanceDocId] = attendanceData;
      }
      final disciplesToCheckForPromotion =
          targetDiscipleId == null ? records.keys.toSet() : {targetDiscipleId};

      final promotionCheck = shouldCheckPromotion
          ? await _backfillMissingAttendanceAndCheck(
              transaction,
              familyId: familyId,
              discipleIds: disciplesToCheckForPromotion,
              mentorUid: mentorUid,
              attendanceById: attendanceById,
            )
          : const _AttendancePromotionCheck(
              eligible: {},
              backfillWrites: [],
            );

      List<PreparedProgressUpdate> preparedUpdates = [];

      final Iterable<MapEntry<String, dynamic>> disciplesToComplete;
      if (targetDiscipleId != null) {
        final record = records[targetDiscipleId];
        disciplesToComplete =
            record == null ? const [] : [MapEntry(targetDiscipleId, record)];
      } else {
        disciplesToComplete = records.entries;
      }

      for (final entry in disciplesToComplete) {
        final discipleId = entry.key;
        final record = entry.value as Map<String, dynamic>? ?? {};
        final status = record['status'] as String?;

        if (status == 'present' || (isSpecialSession && status == 'absent')) {
          final familyActiveData = familyActiveSnap.data();
          final familyActiveWeek = (familyActiveData?['week'] as num?)?.toInt();
          final familyActiveDay = (familyActiveData?['day'] as num?)?.toInt();
          final prepared = await prepareMentorProgress(
            transaction,
            discipleId,
            lessonId,
            week,
            day,
            familyId,
            forceRecalculate: false,
            isPresent: true,
            preserveCurrentProgress: isSpecialSession,
            minimumCurrentLessonIndex: isSpecialSession &&
                    familyActiveWeek != null &&
                    familyActiveDay != null
                ? (familyActiveWeek - 1) * 5 + familyActiveDay
                : null,
            mentorUid: mentorUid,
            attendanceDocId: attendanceDocId,
            allowMentorPromotion:
                !isFinalLesson || promotionCheck.eligible[discipleId] == true,
          );
          if (prepared != null) {
            preparedUpdates.add(prepared);
          }
        }
      }

      var completedFinalBatchLesson =
          week == 12 && day == 5 && records.isNotEmpty && !isSpecialSession;
      if (week == 12 && day == 5 && records.isNotEmpty && isSpecialSession) {
        final preparedDiscipleIds =
            preparedUpdates.map((update) => update.discipleUid).toSet();
        completedFinalBatchLesson = true;
        for (final discipleId in records.keys) {
          if (preparedDiscipleIds.contains(discipleId)) continue;
          final progressSnapshot = await transaction.get(
            _progressCollection
                .doc(discipleId)
                .collection('lesson_progress')
                .doc(lessonId),
          );
          if (progressSnapshot.data()?['completed'] != true) {
            completedFinalBatchLesson = false;
            break;
          }
        }
      }

      _applyAttendanceBackfills(transaction, promotionCheck);
      for (final prepared in preparedUpdates) {
        applyMentorProgress(transaction, prepared);
      }
      if (shouldCheckPromotion && !isFinalLesson) {
        for (final discipleId in disciplesToCheckForPromotion) {
          if (promotionCheck.eligible[discipleId] == true) {
            _promoteDiscipleToMentor(transaction, discipleId);
          }
        }
      }

      if (!isSpecialSession) {
        transaction.update(attendanceRef, {
          'status': 'completed',
          'lessonCompleted': true,
          'lessonCompletedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      if (!isSpecialSession && familyActiveSnap.exists) {
        int nextWeek = week;
        int nextDay = day;
        String nextLessonId;

        if (week == 12 && day == 5) {
          nextWeek = 12;
          nextDay = 5;
        } else if (day == 5) {
          nextWeek = week + 1;
          nextDay = 1;
        } else {
          nextDay = day + 1;
        }

        nextLessonId =
            'week${nextWeek.toString().padLeft(2, '0')}_day${nextDay.toString().padLeft(2, '0')}';

        if (week != 12 || day != 5) {
          transaction.update(familyActiveRef, {
            'week': nextWeek,
            'day': nextDay,
            'lessonId': nextLessonId,
            'lastStartedBy': mentorUid,
            'updatedAt': FieldValue.serverTimestamp(),
            'lessonStartedNotificationSentAt': null,
          });
        }
      }

      if (completedFinalBatchLesson) {
        final completionData = {
          'familyId': familyId,
          'mentorId': mentorUid,
          'lastStartedBy': mentorUid,
          'lessonId': lessonId,
          'week': week,
          'day': day,
          'programCompleted': true,
          'completedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        };
        if (familyActiveSnap.exists) {
          transaction.update(familyActiveRef, completionData);
        } else {
          transaction.set(familyActiveRef, {
            ...completionData,
            'startedAt': FieldValue.serverTimestamp(),
          });
        }

        final archiveData = {
          'isArchived': true,
          'archivedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        };
        transaction.set(
          _firestore.collection('elijah_families').doc(familyId),
          archiveData,
          SetOptions(merge: true),
        );
        transaction.set(
          _firestore.collection('family_chats').doc(familyId),
          archiveData,
          SetOptions(merge: true),
        );
      }
    });
  }

  @override
  Future<void> syncDiscipleToFamilyActiveLesson({
    required String familyId,
    required String discipleId,
    required String completedLessonId,
  }) {
    return _syncProgressToFamilyActiveLesson(
      familyId: familyId,
      discipleId: discipleId,
      requiredCompletedLessonId: completedLessonId,
    );
  }

  @override
  Future<void> reconcileProgressToNextIncompleteLesson({
    required String familyId,
    required String discipleId,
  }) {
    return _syncProgressToFamilyActiveLesson(
      familyId: familyId,
      discipleId: discipleId,
    );
  }

  Future<void> _syncProgressToFamilyActiveLesson({
    required String familyId,
    required String discipleId,
    String? requiredCompletedLessonId,
  }) async {
    final familyLessonRef =
        _firestore.collection('family_active_lessons').doc(familyId);
    final progressRef = _progressCollection.doc(discipleId);
    final userRef = _usersCollection.doc(discipleId);
    final completedLessonSnapshot = await progressRef
        .collection('lesson_progress')
        .where('completed', isEqualTo: true)
        .get();
    final completedLessonIds =
        completedLessonSnapshot.docs.map((doc) => doc.id).toSet();
    final discipleSnapshot = await userRef.get();
    final discipleData =
        discipleSnapshot.data() as Map<String, dynamic>? ?? const {};
    final discipleFirebaseUid = discipleData['firebaseUid'] as String?;
    if (discipleFirebaseUid == null || discipleFirebaseUid.isEmpty) {
      throw StateError(
        'Cannot reconcile family attendance without the student Firebase UID.',
      );
    }
    final attendanceSnapshot = await _firestore
        .collection('attendance')
        .where('familyId', isEqualTo: familyId)
        .where(
          'discipleFirebaseUids',
          arrayContains: discipleFirebaseUid,
        )
        .get();
    final completedAttendanceLessons =
        <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
    for (final attendance in attendanceSnapshot.docs) {
      final attendanceData = attendance.data();
      if (attendanceData['familyId'] != familyId ||
          (attendanceData['lessonCompleted'] != true &&
              attendanceData['attendanceBackfilledAt'] == null)) {
        continue;
      }

      final week = (attendanceData['week'] as num?)?.toInt();
      final day = (attendanceData['day'] as num?)?.toInt();
      if (week == null ||
          week < 1 ||
          week > 12 ||
          day == null ||
          day < 1 ||
          day > 5) {
        continue;
      }

      final lessonId = _lessonIdForIndex((week - 1) * 5 + day);
      final records = attendanceData['records'] as Map<String, dynamic>? ?? {};
      final record = records[discipleId];
      if (record is! Map || record['status'] != 'present') continue;

      final hasUnfinishedCorrection =
          (attendanceData['attendanceCorrections'] as List<dynamic>? ?? [])
              .whereType<Map>()
              .any((correction) =>
                  correction['discipleId'] == discipleId &&
                  correction['previousStatus'] == 'absent' &&
                  correction['newStatus'] == 'present');
      if (hasUnfinishedCorrection && !completedLessonIds.contains(lessonId)) {
        continue;
      }

      completedAttendanceLessons[lessonId] = attendance;
    }

    await _firestore.runTransaction((transaction) async {
      final familyLessonSnapshot = await transaction.get(familyLessonRef);
      final progressSnapshot = await transaction.get(progressRef);
      final userSnapshot = await transaction.get(userRef);
      if (!familyLessonSnapshot.exists || !progressSnapshot.exists) {
        throw StateError(
          'Unable to reconcile progress without the student and active family lesson.',
        );
      }

      if (requiredCompletedLessonId != null) {
        final completedLessonSnapshot = await transaction.get(
          progressRef
              .collection('lesson_progress')
              .doc(requiredCompletedLessonId),
        );
        if (completedLessonSnapshot.data()?['completed'] != true) {
          throw StateError(
            'Cannot synchronize progress before the catch-up lesson is completed.',
          );
        }
      }

      final familyLesson = familyLessonSnapshot.data()!;
      final familyWeek = (familyLesson['week'] as num?)?.toInt();
      final familyDay = (familyLesson['day'] as num?)?.toInt();
      final familyLessonId = familyLesson['lessonId'] as String?;
      if (familyWeek == null ||
          familyDay == null ||
          familyLessonId == null ||
          familyLessonId.isEmpty) {
        throw StateError('The active family lesson data is incomplete.');
      }

      DocumentSnapshot<Map<String, dynamic>>? finalAttendanceSnapshot;
      if (familyWeek == 12 && familyDay == 5) {
        final attendanceId = '${familyId}_week12_day05_week12_day05';
        finalAttendanceSnapshot = await transaction.get(
          _firestore.collection('attendance').doc(attendanceId),
        );
      }

      final progress = UserProgressModel.fromFirestore(progressSnapshot);
      final completedLessonIdsForSync = {...completedLessonIds};
      final attendanceProgressBackfills = <String, Map<String, dynamic>>{};
      for (final entry in completedAttendanceLessons.entries) {
        completedLessonIdsForSync.add(entry.key);
        if (completedLessonIds.contains(entry.key)) continue;

        final attendanceData = entry.value.data();
        final week = (attendanceData['week'] as num).toInt();
        final day = (attendanceData['day'] as num).toInt();
        attendanceProgressBackfills[entry.key] = {
          'lessonId': entry.key,
          'week': week,
          'day': day,
          'version': 1,
          'currentStage': stageToName(LessonStage.stillThirsty),
          'completedStages': LessonStage.values.length,
          'totalStages': LessonStage.values.length,
          'stages': {
            for (final stage in LessonStage.values) stageToName(stage): true,
          },
          'completed': true,
          'completedAt': attendanceData['lessonCompletedAt'] ??
              attendanceData['attendanceBackfilledAt'] ??
              FieldValue.serverTimestamp(),
          'completionSource': 'mentor_attendance',
          'completedBy': attendanceData['markedBy'] ?? 'mentor_attendance',
          'attendanceId': entry.value.id,
          'updatedAt': FieldValue.serverTimestamp(),
        };
      }

      void applyAttendanceProgressBackfills() {
        for (final entry in attendanceProgressBackfills.entries) {
          transaction.set(
            progressRef.collection('lesson_progress').doc(entry.key),
            entry.value,
            SetOptions(merge: true),
          );
        }
      }

      final familyProgramCompleted = familyLesson['programCompleted'] == true ||
          finalAttendanceSnapshot?.data()?['lessonCompleted'] == true;
      final lastAvailableIndex =
          familyProgramCompleted ? 60 : (familyWeek - 1) * 5 + familyDay;
      final currentIndex = (progress.currentWeek - 1) * 5 + progress.currentDay;
      if (!familyProgramCompleted && lastAvailableIndex <= currentIndex) {
        applyAttendanceProgressBackfills();
        return;
      }

      final firstIndex = familyProgramCompleted ? 1 : currentIndex;
      var completedLessonCount = 0;
      final completedLessonsByWeek = List<int>.filled(12, 0);
      int? nextIncompleteIndex;
      for (var index = firstIndex; index <= lastAvailableIndex; index++) {
        final lessonId = _lessonIdForIndex(index);
        if (completedLessonIdsForSync.contains(lessonId)) {
          completedLessonCount++;
          completedLessonsByWeek[(index - 1) ~/ 5]++;
        } else {
          nextIncompleteIndex ??= index;
        }
      }

      if (nextIncompleteIndex == null) {
        if (lastAvailableIndex < 60) {
          applyAttendanceProgressBackfills();
          return;
        }

        applyAttendanceProgressBackfills();
        transaction.set(
          progressRef,
          {
            'currentWeek': 12,
            'currentDay': 5,
            'currentLessonId': 'week12_day05',
            'completedLessons': 60,
            'totalLessonsCompleted': 60,
            'completedWeeks': 12,
            'completionPercentage': 1.0,
            'programProgress': 1.0,
            'programCompleted': true,
            'programCompletedAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
        if (userSnapshot.exists) {
          transaction.update(userRef, {
            'currentWeek': 12,
            'currentDay': 5,
            'completedWeeks': 12,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
        return;
      }

      final nextWeek = ((nextIncompleteIndex - 1) ~/ 5) + 1;
      final nextDay = ((nextIncompleteIndex - 1) % 5) + 1;
      final nextLessonId = _lessonIdForIndex(nextIncompleteIndex);
      if (progress.currentWeek == nextWeek &&
          progress.currentDay == nextDay &&
          progress.currentLessonId == nextLessonId &&
          !progress.programCompleted &&
          attendanceProgressBackfills.isEmpty) {
        return;
      }

      applyAttendanceProgressBackfills();
      transaction.update(
        progressRef,
        {
          'currentWeek': nextWeek,
          'currentDay': nextDay,
          'currentLessonId': nextLessonId,
          'programCompleted': false,
          'programCompletedAt': FieldValue.delete(),
          if (familyProgramCompleted) ...{
            'completedLessons': completedLessonCount,
            'totalLessonsCompleted': completedLessonCount,
            'completedWeeks': completedLessonsByWeek
                .where((lessonsInWeek) => lessonsInWeek == 5)
                .length,
            'completionPercentage': completedLessonCount / 60.0,
            'programProgress': completedLessonCount / 60.0,
          },
          'updatedAt': FieldValue.serverTimestamp(),
        },
      );
      if (userSnapshot.exists) {
        transaction.update(userRef, {
          'currentWeek': nextWeek,
          'currentDay': nextDay,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  String _lessonIdForIndex(int index) {
    final week = ((index - 1) ~/ 5) + 1;
    final day = ((index - 1) % 5) + 1;
    return 'week${week.toString().padLeft(2, '0')}_day${day.toString().padLeft(2, '0')}';
  }

  @override
  Stream<Set<String>> watchCompletedLessonIds(String discipleId) {
    return _progressCollection
        .doc(discipleId)
        .collection('lesson_progress')
        .where('completed', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet());
  }

  @override
  Future<void> completeCorrectedAttendance(
    Transaction transaction,
    String familyId,
    String lessonId,
    int week,
    int day,
    List<String> correctedDiscipleIds,
    String mentorUid,
    String attendanceDocId,
  ) async {
    List<PreparedProgressUpdate> preparedUpdates = [];
    final isFinalLesson = week == 12 && day == 5;
    final discipleProfiles = <String, DocumentSnapshot>{};
    final disciplesToCheckForPromotion = <String>{};

    for (final discipleId in correctedDiscipleIds) {
      final summarySnapshot =
          await transaction.get(_progressCollection.doc(discipleId));
      final profileSnapshot =
          await transaction.get(_usersCollection.doc(discipleId));
      discipleProfiles[discipleId] = profileSnapshot;

      final summaryData =
          summarySnapshot.data() as Map<String, dynamic>? ?? const {};
      final completedLessons =
          (summaryData['completedLessons'] as num?)?.toInt() ?? 0;
      if (isFinalLesson ||
          summaryData['programCompleted'] == true ||
          completedLessons >= 60) {
        disciplesToCheckForPromotion.add(discipleId);
      }

      final prepared = await prepareMentorProgress(
        transaction,
        discipleId,
        lessonId,
        week,
        day,
        familyId,
        forceRecalculate:
            false, // Normal logic, we are just marking them present.
        isPresent: true, // It's a correction to Present
        mentorUid: mentorUid,
        attendanceDocId: attendanceDocId,
        allowMentorPromotion: false,
      );
      if (prepared != null) {
        preparedUpdates.add(prepared);
      }
    }

    final attendanceById = <String, Map<String, dynamic>>{};
    if (disciplesToCheckForPromotion.isNotEmpty) {
      final attendanceHistory = await _firestore
          .collection('attendance')
          .where('familyId', isEqualTo: familyId)
          .get();
      for (final snapshot in attendanceHistory.docs) {
        attendanceById[snapshot.id] = snapshot.data();
      }
    }

    final promotionCheck = disciplesToCheckForPromotion.isEmpty
        ? const _AttendancePromotionCheck(
            eligible: {},
            backfillWrites: [],
          )
        : await _backfillMissingAttendanceAndCheck(
            transaction,
            familyId: familyId,
            discipleIds: disciplesToCheckForPromotion,
            mentorUid: mentorUid,
            attendanceById: attendanceById,
            attendanceDocIdBeingCorrected: attendanceDocId,
          );

    _applyAttendanceBackfills(transaction, promotionCheck);
    for (final prepared in preparedUpdates) {
      applyMentorProgress(transaction, prepared);
    }

    for (final discipleId in disciplesToCheckForPromotion) {
      if (promotionCheck.eligible[discipleId] != true ||
          !discipleProfiles[discipleId]!.exists) {
        continue;
      }
      _promoteDiscipleToMentor(transaction, discipleId);
    }
  }

  Future<_AttendancePromotionCheck> _backfillMissingAttendanceAndCheck(
    Transaction transaction, {
    required String familyId,
    required Set<String> discipleIds,
    required String mentorUid,
    required Map<String, Map<String, dynamic>> attendanceById,
    String? attendanceDocIdBeingCorrected,
  }) async {
    final eligible = {for (final discipleId in discipleIds) discipleId: true};
    final backfillWrites =
        <({DocumentReference<Object?> reference, Map<String, dynamic> data})>[];

    for (var index = 1; index <= 60; index++) {
      final week = ((index - 1) ~/ 5) + 1;
      final day = ((index - 1) % 5) + 1;
      final lessonId =
          'week${week.toString().padLeft(2, '0')}_day${day.toString().padLeft(2, '0')}';
      final attendanceId =
          '${familyId}_${lessonId}_week${week.toString().padLeft(2, '0')}_day${day.toString().padLeft(2, '0')}';
      final attendanceRef =
          _firestore.collection('attendance').doc(attendanceId);
      final queriedData = attendanceById[attendanceId];
      var records = Map<String, dynamic>.from(
        queriedData?['records'] as Map<String, dynamic>? ?? const {},
      );
      final hasMissingRecord = discipleIds.any((discipleId) {
        return attendanceId != attendanceDocIdBeingCorrected &&
            (records[discipleId] == null || records[discipleId] is! Map);
      });
      final latestSnapshot =
          hasMissingRecord ? await transaction.get(attendanceRef) : null;
      final latestData = latestSnapshot?.data();
      final data = latestSnapshot == null
          ? queriedData
          : latestSnapshot.exists
              ? latestData
              : null;
      if (data != null &&
          data['familyId'] != null &&
          data['familyId'] != familyId) {
        for (final discipleId in discipleIds) {
          eligible[discipleId] = false;
        }
        continue;
      }
      if (latestSnapshot != null) {
        records = Map<String, dynamic>.from(
          data?['records'] as Map<String, dynamic>? ?? const {},
        );
      }

      var recordsChanged = false;
      for (final discipleId in discipleIds) {
        if (attendanceId == attendanceDocIdBeingCorrected) {
          continue;
        }

        final record = records[discipleId];
        if (record == null || record is! Map) {
          records[discipleId] = {
            'status': 'present',
            'markedAt': FieldValue.serverTimestamp(),
            'markedBy': mentorUid,
            'backfilledMissingAttendance': true,
          };
          recordsChanged = true;
          continue;
        }

        if (record['status'] != 'present') {
          eligible[discipleId] = false;
        }
      }

      if (!recordsChanged) continue;

      backfillWrites.add((
        reference: attendanceRef,
        data: {
          'familyId': familyId,
          'lessonId': lessonId,
          'week': week,
          'day': day,
          'records': records,
          'attendanceBackfilledAt': FieldValue.serverTimestamp(),
          'attendanceBackfilledBy': mentorUid,
          if (data == null) ...{
            'status': 'completed',
            'markedBy': mentorUid,
            'createdAt': FieldValue.serverTimestamp(),
          },
          'updatedAt': FieldValue.serverTimestamp(),
        },
      ));
    }

    return _AttendancePromotionCheck(
      eligible: eligible,
      backfillWrites: backfillWrites,
    );
  }

  void _applyAttendanceBackfills(
    Transaction transaction,
    _AttendancePromotionCheck check,
  ) {
    for (final write in check.backfillWrites) {
      transaction.set(write.reference, write.data, SetOptions(merge: true));
    }
  }

  void _promoteDiscipleToMentor(Transaction transaction, String discipleId) {
    transaction.update(_usersCollection.doc(discipleId), {
      'userType': 'mentor',
      'role': 'mentor',
      'hasCompletedJourney': true,
      'mentorAvailable': false,
      'mentorProfileCompleted': false,
      'disciplesMentored': 0,
      'familiesConnected': 0,
      'activeDisciplesCount': 0,
      'activeFamiliesCount': 0,
      'mentorRating': 0.0,
      'currentDiscipleCount': 0,
      'maxDiscipleCapacity': 12,
      'mentorJoinedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> saveLessonResponseDraft({
    required String uid,
    required String lessonId,
    required String journeyType,
    List<String>? connectAnswers,
    List<String>? discoverAnswers,
    List<String>? challengeAnswers,
    String? challengeResponse,
  }) async {
    final docRef = _progressCollection
        .doc(uid)
        .collection('lesson_progress')
        .doc(lessonId);

    final updates = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (connectAnswers != null) {
      updates['connectAnswers'] = connectAnswers;
    }
    if (discoverAnswers != null) {
      updates['discoverAnswers'] = discoverAnswers;
    }
    if (challengeAnswers != null) {
      updates['challengeAnswers'] = challengeAnswers;
    }
    if (challengeResponse != null) {
      updates['challengeResponse'] = challengeResponse;
    }

    await docRef.set(updates, SetOptions(merge: true));
  }

  @override
  Future<void> submitLessonResponses({
    required String uid,
    required String lessonId,
    required String journeyType,
  }) async {
    final docRef = _progressCollection
        .doc(uid)
        .collection('lesson_progress')
        .doc(lessonId);

    final updates = <String, dynamic>{
      'submitted': true,
      'submittedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    try {
      await docRef.set(updates, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error submitting lesson responses: $e');
    }
  }
}
