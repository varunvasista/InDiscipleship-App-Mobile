import 'package:cloud_firestore/cloud_firestore.dart';

enum LessonStage {
  preCheckin,
  checkIn,
  connect,
  discover,
  challenge,
  stillThirsty,
}

LessonStage parseLessonStage(String? name) {
  switch (name) {
    case 'preCheckin':
    case 'pre_checkin':
      return LessonStage.preCheckin;
    case 'checkIn':
    case 'check_in':
      return LessonStage.checkIn;
    case 'connect':
      return LessonStage.connect;
    case 'discover':
      return LessonStage.discover;
    case 'challenge':
      return LessonStage.challenge;
    case 'stillThirsty':
    case 'still_thirsty':
      return LessonStage.stillThirsty;
    default:
      return LessonStage.connect;
  }
}

String stageToName(LessonStage stage) {
  switch (stage) {
    case LessonStage.preCheckin:
      return 'preCheckin';
    case LessonStage.checkIn:
      return 'checkIn';
    case LessonStage.connect:
      return 'connect';
    case LessonStage.discover:
      return 'discover';
    case LessonStage.challenge:
      return 'challenge';
    case LessonStage.stillThirsty:
      return 'stillThirsty';
  }
}

class UserProgressModel {
  final String uid;
  final String journeyType;
  final int currentWeek;
  final int currentDay;
  final String currentLessonId;
  final int completedLessons;
  final int completedWeeks;
  final double completionPercentage;
  final int dayStreak;
  final String? lastCompletedDate;
  final DateTime? lastCompletedAt;
  final DateTime? lastActiveAt;
  final int totalMinutesSpent;
  final bool programCompleted;
  final DateTime? programCompletedAt;
  final DateTime? startedAt;
  final DateTime? updatedAt;

  UserProgressModel({
    required this.uid,
    required this.journeyType,
    required this.currentWeek,
    required this.currentDay,
    required this.currentLessonId,
    required this.completedLessons,
    required this.completedWeeks,
    required this.completionPercentage,
    required this.dayStreak,
    this.lastCompletedDate,
    this.lastCompletedAt,
    this.lastActiveAt,
    required this.totalMinutesSpent,
    required this.programCompleted,
    this.programCompletedAt,
    this.startedAt,
    this.updatedAt,
  });

  factory UserProgressModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final completedLessons = data['completedLessons'] as int? ?? 0;

    return UserProgressModel(
      uid: doc.id,
      journeyType: data['journeyType'] as String? ?? 'without_mentor',
      currentWeek: data['currentWeek'] as int? ?? 1,
      currentDay: data['currentDay'] as int? ?? 1,
      currentLessonId: data['currentLessonId'] as String? ?? 'week01_day01',
      completedLessons: completedLessons,
      completedWeeks: data['completedWeeks'] as int? ?? 0,
      completionPercentage:
          (data['completionPercentage'] as num?)?.toDouble() ??
              (completedLessons / 60.0),
      dayStreak: data['dayStreak'] as int? ?? 0,
      lastCompletedDate: data['lastCompletedDate'] as String?,
      lastCompletedAt: (data['lastCompletedAt'] as Timestamp?)?.toDate(),
      lastActiveAt: (data['lastActiveAt'] as Timestamp?)?.toDate(),
      totalMinutesSpent: data['totalMinutesSpent'] as int? ?? 0,
      programCompleted: data['programCompleted'] as bool? ?? false,
      programCompletedAt: (data['programCompletedAt'] as Timestamp?)?.toDate(),
      startedAt: (data['startedAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'journeyType': journeyType,
      'currentWeek': currentWeek,
      'currentDay': currentDay,
      'currentLessonId': currentLessonId,
      'completedLessons': completedLessons,
      'completedWeeks': completedWeeks,
      'completionPercentage': completionPercentage,
      'dayStreak': dayStreak,
      'lastCompletedDate': lastCompletedDate,
      if (lastCompletedAt != null)
        'lastCompletedAt': Timestamp.fromDate(lastCompletedAt!),
      if (lastActiveAt != null)
        'lastActiveAt': Timestamp.fromDate(lastActiveAt!),
      'totalMinutesSpent': totalMinutesSpent,
      'programCompleted': programCompleted,
      if (programCompletedAt != null)
        'programCompletedAt': Timestamp.fromDate(programCompletedAt!),
      if (startedAt != null) 'startedAt': Timestamp.fromDate(startedAt!),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  UserProgressModel copyWith({
    String? uid,
    String? journeyType,
    int? currentWeek,
    int? currentDay,
    String? currentLessonId,
    int? completedLessons,
    int? completedWeeks,
    double? completionPercentage,
    int? dayStreak,
    String? lastCompletedDate,
    DateTime? lastCompletedAt,
    DateTime? lastActiveAt,
    int? totalMinutesSpent,
    bool? programCompleted,
    DateTime? programCompletedAt,
    DateTime? startedAt,
    DateTime? updatedAt,
  }) {
    return UserProgressModel(
      uid: uid ?? this.uid,
      journeyType: journeyType ?? this.journeyType,
      currentWeek: currentWeek ?? this.currentWeek,
      currentDay: currentDay ?? this.currentDay,
      currentLessonId: currentLessonId ?? this.currentLessonId,
      completedLessons: completedLessons ?? this.completedLessons,
      completedWeeks: completedWeeks ?? this.completedWeeks,
      completionPercentage: completionPercentage ?? this.completionPercentage,
      dayStreak: dayStreak ?? this.dayStreak,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
      lastCompletedAt: lastCompletedAt ?? this.lastCompletedAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      totalMinutesSpent: totalMinutesSpent ?? this.totalMinutesSpent,
      programCompleted: programCompleted ?? this.programCompleted,
      programCompletedAt: programCompletedAt ?? this.programCompletedAt,
      startedAt: startedAt ?? this.startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class LessonProgressModel {
  final String lessonId;
  final int week;
  final int day;
  final int version;
  final LessonStage currentStage;
  final int completedStages;
  final int totalStages;
  final Map<LessonStage, bool> stages;
  final bool completed;
  final DateTime? completedAt;
  final DateTime? updatedAt;
  final String? completionSource;
  final String? completedBy;
  final String? attendanceId;

  // Participant Responses
  final List<String> connectAnswers;
  final List<String> discoverAnswers;
  final List<String> challengeAnswers;
  final String? challengeResponse;
  final bool submitted;
  final DateTime? submittedAt;

  LessonProgressModel({
    required this.lessonId,
    required this.week,
    required this.day,
    this.version = 1,
    required this.currentStage,
    this.completedStages = 0,
    required this.totalStages,
    required this.stages,
    this.completed = false,
    this.completedAt,
    this.updatedAt,
    this.completionSource,
    this.completedBy,
    this.attendanceId,
    this.connectAnswers = const [],
    this.discoverAnswers = const [],
    this.challengeAnswers = const [],
    this.challengeResponse,
    this.submitted = false,
    this.submittedAt,
  });

  factory LessonProgressModel.fromFirestore(
      DocumentSnapshot doc, int totalStages, LessonStage defaultStage) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final stagesRaw = data['stages'] as Map<String, dynamic>? ?? {};

    final Map<LessonStage, bool> stages = {};
    for (final stage in LessonStage.values) {
      final camel = stageToName(stage);
      final snake = camel == 'preCheckin'
          ? 'pre_checkin'
          : (camel == 'checkIn'
              ? 'check_in'
              : (camel == 'stillThirsty' ? 'still_thirsty' : camel));
      stages[stage] = (stagesRaw[camel] as bool? ?? false) ||
          (stagesRaw[snake] as bool? ?? false);
    }

    return LessonProgressModel(
      lessonId: doc.id,
      week: data['week'] as int? ?? 1,
      day: data['day'] as int? ?? 1,
      version: data['version'] as int? ?? 1,
      currentStage: parseLessonStage(data['currentStage'] as String?),
      completedStages: data['completedStages'] as int? ?? 0,
      totalStages: data['totalStages'] as int? ?? totalStages,
      stages: stages,
      completed: data['completed'] as bool? ?? false,
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      completionSource: data['completionSource'] as String?,
      completedBy: data['completedBy'] as String?,
      attendanceId: data['attendanceId'] as String?,
      connectAnswers: List<String>.from(data['connectAnswers'] ?? []),
      discoverAnswers: List<String>.from(data['discoverAnswers'] ?? []),
      challengeAnswers: List<String>.from(data['challengeAnswers'] ?? []),
      challengeResponse: data['challengeResponse'] as String?,
      submitted: data['submitted'] as bool? ?? false,
      submittedAt: (data['submittedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    final Map<String, bool> stagesMap = {};
    stages.forEach((k, v) {
      stagesMap[stageToName(k)] = v;
    });

    return {
      'week': week,
      'day': day,
      'version': version,
      'currentStage': stageToName(currentStage),
      'completedStages': completedStages,
      'totalStages': totalStages,
      'stages': stagesMap,
      'completed': completed,
      if (completedAt != null) 'completedAt': Timestamp.fromDate(completedAt!),
      'updatedAt': FieldValue.serverTimestamp(),
      if (completionSource != null) 'completionSource': completionSource,
      if (completedBy != null) 'completedBy': completedBy,
      if (attendanceId != null) 'attendanceId': attendanceId,
      'connectAnswers': connectAnswers,
      'discoverAnswers': discoverAnswers,
      'challengeAnswers': challengeAnswers,
      if (challengeResponse != null) 'challengeResponse': challengeResponse,
      'submitted': submitted,
      if (submittedAt != null) 'submittedAt': Timestamp.fromDate(submittedAt!),
    };
  }

  LessonProgressModel copyWith({
    String? lessonId,
    int? week,
    int? day,
    int? version,
    LessonStage? currentStage,
    int? completedStages,
    int? totalStages,
    Map<LessonStage, bool>? stages,
    bool? completed,
    DateTime? completedAt,
    DateTime? updatedAt,
    String? completionSource,
    String? completedBy,
    String? attendanceId,
    List<String>? connectAnswers,
    List<String>? discoverAnswers,
    List<String>? challengeAnswers,
    String? challengeResponse,
    bool? submitted,
    DateTime? submittedAt,
  }) {
    return LessonProgressModel(
      lessonId: lessonId ?? this.lessonId,
      week: week ?? this.week,
      day: day ?? this.day,
      version: version ?? this.version,
      currentStage: currentStage ?? this.currentStage,
      completedStages: completedStages ?? this.completedStages,
      totalStages: totalStages ?? this.totalStages,
      stages: stages ?? this.stages,
      completed: completed ?? this.completed,
      completedAt: completedAt ?? this.completedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completionSource: completionSource ?? this.completionSource,
      completedBy: completedBy ?? this.completedBy,
      attendanceId: attendanceId ?? this.attendanceId,
      connectAnswers: connectAnswers ?? this.connectAnswers,
      discoverAnswers: discoverAnswers ?? this.discoverAnswers,
      challengeAnswers: challengeAnswers ?? this.challengeAnswers,
      challengeResponse: challengeResponse ?? this.challengeResponse,
      submitted: submitted ?? this.submitted,
      submittedAt: submittedAt ?? this.submittedAt,
    );
  }
}

class LessonCompletionModel {
  final int week;
  final int day;
  final String lessonId;
  final DateTime completedAt;
  final int timeSpent;

  LessonCompletionModel({
    required this.week,
    required this.day,
    required this.lessonId,
    required this.completedAt,
    required this.timeSpent,
  });

  factory LessonCompletionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return LessonCompletionModel(
      week: data['week'] as int? ?? 1,
      day: data['day'] as int? ?? 1,
      lessonId: data['lessonId'] as String? ?? doc.id,
      completedAt:
          (data['completedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      timeSpent: data['timeSpent'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'week': week,
      'day': day,
      'lessonId': lessonId,
      'completedAt': FieldValue.serverTimestamp(),
      'timeSpent': timeSpent,
    };
  }
}
