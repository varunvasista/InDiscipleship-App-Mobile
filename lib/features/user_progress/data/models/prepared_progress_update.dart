class PreparedProgressUpdate {
  final String discipleUid;
  final String lessonId;
  final int week;
  final int day;
  final String familyId;
  final String mentorUid;
  final String attendanceDocId;
  final String completionSource;
  final bool isPresent;
  final bool forceRecalculate;

  // These map to data that will be used in transaction.set() or transaction.update()
  final Map<String, dynamic>? lessonProgressUpdate;
  final Map<String, dynamic>? summaryUpdates;
  final Map<String, dynamic>? userDocUpdates;

  final Map<String, dynamic>? historicalCompletionUpdate;
  final String? historicalCompletionRefId;

  // Flags to dictate the execution path in Phase 2
  final bool isRollback;
  final bool justGraduated;

  PreparedProgressUpdate({
    required this.discipleUid,
    required this.lessonId,
    required this.week,
    required this.day,
    required this.familyId,
    required this.mentorUid,
    required this.attendanceDocId,
    required this.completionSource,
    required this.isPresent,
    required this.forceRecalculate,
    this.lessonProgressUpdate,
    this.summaryUpdates,
    this.userDocUpdates,
    this.historicalCompletionUpdate,
    this.historicalCompletionRefId,
    this.isRollback = false,
    this.justGraduated = false,
  });
}
