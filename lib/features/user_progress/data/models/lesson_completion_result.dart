class LessonCompletionResult {
  final bool lessonCompleted;
  final bool justGraduated;
  final bool progressSuppressed;

  const LessonCompletionResult({
    required this.lessonCompleted,
    this.justGraduated = false,
    this.progressSuppressed = false,
  });
}
