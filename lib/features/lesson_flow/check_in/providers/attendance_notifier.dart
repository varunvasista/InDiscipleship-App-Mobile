import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/models/attendance_model.dart';
import 'package:indiscipleship/repositories/attendance_repository.dart';

class AttendanceState {
  final Map<String, AttendanceStatus> originalSelections;
  final Map<String, AttendanceStatus> selections;
  final Map<String, bool?> originalChallengeSelections;
  final Map<String, bool?> challengeSelections;
  final AttendanceDocumentStatus documentStatus;
  final bool isLoading;

  bool get hasPendingCorrections {
    if (documentStatus != AttendanceDocumentStatus.completed) {
      return false;
    }

    for (final entry in selections.entries) {
      if (originalSelections[entry.key] != entry.value) return true;
    }

    for (final entry in challengeSelections.entries) {
      if (originalChallengeSelections[entry.key] != entry.value) {
        return true;
      }
    }

    return false;
  }

  AttendanceState({
    this.originalSelections = const {},
    required this.selections,
    this.originalChallengeSelections = const {},
    this.challengeSelections = const {},
    this.documentStatus = AttendanceDocumentStatus.draft,
    this.isLoading = true,
  });

  AttendanceState copyWith({
    Map<String, AttendanceStatus>? originalSelections,
    Map<String, AttendanceStatus>? selections,
    Map<String, bool?>? originalChallengeSelections,
    Map<String, bool?>? challengeSelections,
    AttendanceDocumentStatus? documentStatus,
    bool? isLoading,
  }) {
    return AttendanceState(
      originalSelections: originalSelections ?? this.originalSelections,
      selections: selections ?? this.selections,
      originalChallengeSelections:
          originalChallengeSelections ?? this.originalChallengeSelections,
      challengeSelections: challengeSelections ?? this.challengeSelections,
      documentStatus: documentStatus ?? this.documentStatus,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AttendanceNotifier extends Notifier<AttendanceState> {
  String? _initializedFamilyId;
  String? _initializedLessonId;
  int? _initializedWeek;
  int? _initializedDay;
  int _loadGeneration = 0;

  @override
  AttendanceState build() {
    return AttendanceState(selections: {}, isLoading: true);
  }

  Future<void> load(
    String familyId,
    String lessonId,
    int week,
    int day, {
    bool forceRefresh = false,
  }) async {
    final sameSession = _initializedFamilyId == familyId &&
        _initializedLessonId == lessonId &&
        _initializedWeek == week &&
        _initializedDay == day;

    if (sameSession && !forceRefresh) {
      return;
    }

    _initializedFamilyId = familyId;
    _initializedLessonId = lessonId;
    _initializedWeek = week;
    _initializedDay = day;
    final generation = ++_loadGeneration;

    state = state.copyWith(isLoading: true);

    try {
      final doc = await ref.read(attendanceRepositoryProvider).getAttendance(
            familyId: familyId,
            lessonId: lessonId,
            week: week,
            day: day,
          );

      if (generation != _loadGeneration) return;

      if (doc == null) {
        state = AttendanceState(
          selections: {},
          challengeSelections: {},
          originalSelections: {},
          originalChallengeSelections: {},
          documentStatus: AttendanceDocumentStatus.draft,
          isLoading: false,
        );
        return;
      }

      final attendance = <String, AttendanceStatus>{};
      final challenges = <String, bool?>{};

      doc.records.forEach((id, record) {
        attendance[id] = record.status;
        challenges[id] = record.isPreviousChallenge;
      });

      state = AttendanceState(
        originalSelections: Map.from(attendance),
        selections: attendance,
        originalChallengeSelections: Map.from(challenges),
        challengeSelections: challenges,
        documentStatus: doc.status,
        isLoading: false,
      );
    } catch (error, stack) {
      debugPrint('Error loading attendance: $error\n$stack');

      if (generation != _loadGeneration) return;

      // Allow the next screen visit to retry instead of caching a failed load.
      _initializedFamilyId = null;
      _initializedLessonId = null;
      _initializedWeek = null;
      _initializedDay = null;

      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  void toggleStatus(String discipleId) {
    final current = state.selections[discipleId] ?? AttendanceStatus.unmarked;
    final original =
        state.originalSelections[discipleId] ?? AttendanceStatus.unmarked;

    AttendanceStatus next;

    if (state.documentStatus == AttendanceDocumentStatus.completed) {
      if (original == AttendanceStatus.present) return;

      next = current == AttendanceStatus.present
          ? original
          : AttendanceStatus.present;
    } else {
      next = switch (current) {
        AttendanceStatus.unmarked => AttendanceStatus.present,
        AttendanceStatus.present => AttendanceStatus.absent,
        AttendanceStatus.absent => AttendanceStatus.unmarked,
      };
    }

    state = state.copyWith(
      selections: {...state.selections, discipleId: next},
    );
  }

  /// Local-only update. No Firestore write happens on chip tap.
  void setPreviousChallenge(String discipleId, bool? completed) {
    state = state.copyWith(
      challengeSelections: {
        ...state.challengeSelections,
        discipleId: completed,
      },
    );
  }

  void setCompletedState(FamilyAttendanceModel doc) {
    final attendance = <String, AttendanceStatus>{};
    final challenges = <String, bool?>{};

    doc.records.forEach((id, record) {
      attendance[id] = record.status;
      challenges[id] = record.isPreviousChallenge;
    });

    state = state.copyWith(
      originalSelections: Map.from(attendance),
      selections: attendance,
      originalChallengeSelections: Map.from(challenges),
      challengeSelections: challenges,
      documentStatus: doc.status,
    );
  }
}

final attendanceNotifierProvider =
    NotifierProvider<AttendanceNotifier, AttendanceState>(
        AttendanceNotifier.new);
