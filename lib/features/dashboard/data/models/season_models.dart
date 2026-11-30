class WeekJourneyModel {
  final int weekNumber;
  final String title;
  final String description;
  final String purpose;
  final bool isCompleted;
  final bool isCurrent;
  final bool isLocked;
  final double progressPercent;

  const WeekJourneyModel({
    required this.weekNumber,
    required this.title,
    required this.description,
    required this.purpose,
    required this.isCompleted,
    required this.isCurrent,
    required this.isLocked,
    this.progressPercent = 0.0,
  });
}

class FlockModel {
  final String id;
  final String nameKey;
  final int memberCount;

  const FlockModel({
    required this.id,
    required this.nameKey,
    required this.memberCount,
  });
}

class FamilyModel {
  final String id;
  final String imageUrl;
  final String descKey;

  const FamilyModel({
    required this.id,
    this.imageUrl = '',
    required this.descKey,
  });
}

class DiscipleModel {
  final String id;
  final String nameKey;
  final String avatarUrl;
  final String status;
  final String growth;
  final int level;

  const DiscipleModel({
    required this.id,
    required this.nameKey,
    this.avatarUrl = '',
    required this.status,
    required this.growth,
    required this.level,
  });
}

class CommunitySummaryModel {
  final int elijahFamiliesCount;
  final int elishaFamiliesCount;
  final int pendingInvitationsCount;

  const CommunitySummaryModel({
    required this.elijahFamiliesCount,
    required this.elishaFamiliesCount,
    required this.pendingInvitationsCount,
  });
}
