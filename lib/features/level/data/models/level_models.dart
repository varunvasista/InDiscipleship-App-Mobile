import 'package:flutter/material.dart';

enum LessonStatus { completed, active, locked }

class LessonDayModel {
  final String id;
  final String dayKey;
  final String titleKey;
  final LessonStatus status;

  const LessonDayModel({
    required this.id,
    required this.dayKey,
    required this.titleKey,
    required this.status,
  });
}

class WeeklyToolModel {
  final String id;
  final String titleKey;
  final IconData icon;
  final Color iconBackgroundColor;

  const WeeklyToolModel({
    required this.id,
    required this.titleKey,
    required this.icon,
    required this.iconBackgroundColor,
  });
}

class LevelOverviewModel {
  final String titleKey;
  final String subtitleKey;
  final String heroVideoDuration;
  final String heroTitleKey;
  final String heroSubtitleKey;
  final int completedLessons;
  final int totalLessons;
  final String progressDescKey;
  final List<LessonDayModel> dailyLessons;
  final List<WeeklyToolModel> weeklyTools;

  const LevelOverviewModel({
    required this.titleKey,
    required this.subtitleKey,
    required this.heroVideoDuration,
    required this.heroTitleKey,
    required this.heroSubtitleKey,
    required this.completedLessons,
    required this.totalLessons,
    required this.progressDescKey,
    required this.dailyLessons,
    required this.weeklyTools,
  });
}
