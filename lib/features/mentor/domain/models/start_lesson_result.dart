enum StartLessonStatus {
  started,
  alreadyStarted,
  completed,
  error,
}

class StartLessonResult {
  final StartLessonStatus status;
  final String familyId;
  final String lessonId;
  final int week;
  final int day;
  final String? errorMessage;

  StartLessonResult({
    required this.status,
    required this.familyId,
    required this.lessonId,
    required this.week,
    required this.day,
    this.errorMessage,
  });
}
