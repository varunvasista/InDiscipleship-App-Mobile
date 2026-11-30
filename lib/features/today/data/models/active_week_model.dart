class ActiveWeekModel {
  final int weekNumber;
  final String weekTitle;
  final String subtitle;
  final String videoTitle;
  final String videoDescription;
  final String videoThumbnail;
  final String videoDuration;
  final int completedLessons;
  final int totalLessons;
  final String progressMessage;
  final List<DailyLessonModel> lessons;
  final List<WeeklyToolModel> tools;

  const ActiveWeekModel({
    required this.weekNumber,
    required this.weekTitle,
    required this.subtitle,
    required this.videoTitle,
    required this.videoDescription,
    required this.videoThumbnail,
    required this.videoDuration,
    required this.completedLessons,
    required this.totalLessons,
    required this.progressMessage,
    required this.lessons,
    required this.tools,
  });
}

enum LessonStatus { completed, active, locked }

class DailyLessonModel {
  final int dayNumber;
  final String title;
  final String description;
  final LessonStatus status;

  const DailyLessonModel({
    required this.dayNumber,
    required this.title,
    required this.description,
    required this.status,
  });
}

class WeeklyToolModel {
  final String titleKey;
  final String icon;

  const WeeklyToolModel({required this.titleKey, required this.icon});
}
