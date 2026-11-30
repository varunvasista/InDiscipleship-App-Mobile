import 'package:flutter/material.dart';

enum SessionStageStatus { completed, active, upcoming }

class SessionStageModel {
  final String id;
  final String titleKey;
  final String subtitleKey;
  final SessionStageStatus status;
  final Color accentColor;
  final IconData icon;
  final bool hasStartButton;
  final bool hasBadge;

  const SessionStageModel({
    required this.id,
    required this.titleKey,
    required this.subtitleKey,
    required this.status,
    required this.accentColor,
    required this.icon,
    this.hasStartButton = false,
    this.hasBadge = false,
  });
}

class TodaySessionModel {
  final String badgeTextKey;
  final String titleKey;
  final String descriptionKey;
  final int completedStages;
  final int totalStages;
  final List<SessionStageModel> stages;

  const TodaySessionModel({
    required this.badgeTextKey,
    required this.titleKey,
    required this.descriptionKey,
    required this.completedStages,
    required this.totalStages,
    required this.stages,
  });
}
