import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  // Existing auth & signup fields
  final bool acceptedTerms;
  final DateTime? acceptedTermsAt;
  final String ageGroup;
  final DateTime? createdAt;
  final int failedVerificationAttempts;
  final String fullName;
  final String journeyType;
  final String language;
  final String country;
  final String passwordHash;
  final String role;
  final String salt;
  final Map<String, String> securityAnswers;
  final String username;
  final String usernameLower;
  final DateTime? verificationBlockedUntil;

  // New non-progress fields in user doc
  final DateTime? updatedAt;
  final DateTime? lastLoginAt;
  final bool isActive;
  final String profileImageUrl;
  final String mentorId;
  final String mentorName;
  final bool isMentor;
  final String? mentorStatus;
  final DateTime? mentorSince;
  final bool programCompleted;
  final DateTime? programCompletedAt;

  // Progress data fields (stored in user_progress collection, mapped for UI convenience)
  final int currentWeek;
  final int currentDay;
  final String currentLessonId;
  final int completedLessons;
  final int totalLessonsCompleted;
  final double programProgress;
  final DateTime? progressStartedAt;
  final DateTime? progressUpdatedAt;

  // UI backward-compatibility fields
  final int dayStreak;
  final int badges;

  UserModel({
    required this.acceptedTerms,
    this.acceptedTermsAt,
    required this.ageGroup,
    this.createdAt,
    required this.failedVerificationAttempts,
    required this.fullName,
    required this.journeyType,
    required this.language,
    required this.country,
    required this.passwordHash,
    required this.role,
    required this.salt,
    required this.securityAnswers,
    required this.username,
    required this.usernameLower,
    this.verificationBlockedUntil,
    this.updatedAt,
    this.lastLoginAt,
    required this.isActive,
    required this.profileImageUrl,
    required this.mentorId,
    required this.mentorName,
    this.isMentor = false,
    this.mentorStatus,
    this.mentorSince,
    this.programCompleted = false,
    this.programCompletedAt,
    // Progress fields
    this.currentWeek = 1,
    this.currentDay = 1,
    this.currentLessonId = "",
    this.completedLessons = 0,
    this.totalLessonsCompleted = 0,
    this.programProgress = 0.0,
    this.progressStartedAt,
    this.progressUpdatedAt,
    // UI fields
    this.dayStreak = 0,
    this.badges = 6,
  });

  double get progressPercentage => programProgress;

  factory UserModel.fromFirestore({
    required DocumentSnapshot userDoc,
    DocumentSnapshot? progressDoc,
  }) {
    final userData = userDoc.data() as Map<String, dynamic>? ?? {};

    // Parse security answers
    final secAnswersRaw =
        userData['securityAnswers'] as Map<String, dynamic>? ?? {};
    final securityAnswers =
        secAnswersRaw.map((k, v) => MapEntry(k, v.toString()));

    // Parse user progress if provided
    final progressData = progressDoc?.data() as Map<String, dynamic>? ?? {};

    return UserModel(
      acceptedTerms: userData['acceptedTerms'] as bool? ?? false,
      acceptedTermsAt: _parseDateTime(userData['acceptedTermsAt']),
      ageGroup: userData['ageGroup'] as String? ?? '',
      createdAt: _parseDateTime(userData['createdAt']),
      failedVerificationAttempts:
          (userData['failedVerificationAttempts'] as num?)?.toInt() ?? 0,
      fullName: userData['fullName'] as String? ?? 'Guest',
      journeyType: userData['journeyType'] as String? ?? 'without_mentor',
      language: userData['language'] as String? ?? 'English',
      country: userData['country'] as String? ?? '',
      passwordHash: userData['passwordHash'] as String? ?? '',
      role: userData['role'] as String? ?? 'disciple',
      salt: userData['salt'] as String? ?? '',
      securityAnswers: securityAnswers,
      username: userData['username'] as String? ?? 'Guest',
      usernameLower: userData['usernameLower'] as String? ?? 'guest',
      verificationBlockedUntil:
          _parseDateTime(userData['verificationBlockedUntil']),
      updatedAt: _parseDateTime(userData['updatedAt']),
      lastLoginAt: _parseDateTime(userData['lastLoginAt']),
      isActive: userData['isActive'] as bool? ?? true,
      profileImageUrl: userData['profileImageUrl'] as String? ?? '',
      mentorId: userData['mentorId'] as String? ?? '',
      mentorName: userData['mentorName'] as String? ?? '',
      isMentor: userData['isMentor'] as bool? ?? false,
      mentorStatus: userData['mentorStatus'] as String?,
      mentorSince: _parseDateTime(userData['mentorSince']),
      programCompleted: userData['programCompleted'] as bool? ?? false,
      programCompletedAt: _parseDateTime(userData['programCompletedAt']),

      // Progress fields mapped from progressDoc
      currentWeek: (progressData['currentWeek'] as num?)?.toInt() ?? 1,
      currentDay: (progressData['currentDay'] as num?)?.toInt() ?? 1,
      currentLessonId: progressData['currentLessonId'] as String? ?? '',
      completedLessons:
          (progressData['completedLessons'] as num?)?.toInt() ?? 0,
      totalLessonsCompleted:
          (progressData['totalLessonsCompleted'] as num?)?.toInt() ?? 0,
      programProgress:
          (progressData['programProgress'] as num?)?.toDouble() ?? 0.0,
      progressStartedAt: _parseDateTime(progressData['startedAt']),
      progressUpdatedAt: _parseDateTime(progressData['updatedAt']),

      // UI backward-compatibility
      dayStreak: (userData['dayStreak'] as num? ??
              progressData['dayStreak'] as num? ??
              0)
          .toInt(),
      badges: (userData['badges'] as num? ??
              userData['badgeCount'] as num? ??
              progressData['badgeCount'] as num? ??
              0)
          .toInt(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'acceptedTerms': acceptedTerms,
      'acceptedTermsAt': _dateTimeToTimestamp(acceptedTermsAt),
      'ageGroup': ageGroup,
      'createdAt': _dateTimeToTimestamp(createdAt),
      'failedVerificationAttempts': failedVerificationAttempts,
      'fullName': fullName,
      'journeyType': journeyType,
      'language': language,
      'country': country,
      'passwordHash': passwordHash,
      'role': role,
      'salt': salt,
      'securityAnswers': securityAnswers,
      'username': username,
      'usernameLower': usernameLower,
      'verificationBlockedUntil':
          _dateTimeToTimestamp(verificationBlockedUntil),
      'updatedAt': _dateTimeToTimestamp(updatedAt),
      'lastLoginAt': _dateTimeToTimestamp(lastLoginAt),
      'isActive': isActive,
      'profileImageUrl': profileImageUrl,
      'mentorId': mentorId,
      'mentorName': mentorName,
      'isMentor': isMentor,
      'mentorStatus': mentorStatus,
      'mentorSince': _dateTimeToTimestamp(mentorSince),
      'programCompleted': programCompleted,
      'programCompletedAt': _dateTimeToTimestamp(programCompletedAt),
      'dayStreak': dayStreak,
      'badgeCount': badges,
    };
  }

  UserModel copyWith({
    bool? acceptedTerms,
    DateTime? acceptedTermsAt,
    String? ageGroup,
    DateTime? createdAt,
    int? failedVerificationAttempts,
    String? fullName,
    String? journeyType,
    String? language,
    String? country,
    String? passwordHash,
    String? role,
    String? salt,
    Map<String, String>? securityAnswers,
    String? username,
    String? usernameLower,
    DateTime? verificationBlockedUntil,
    DateTime? updatedAt,
    DateTime? lastLoginAt,
    bool? isActive,
    String? profileImageUrl,
    String? mentorId,
    String? mentorName,
    bool? isMentor,
    String? mentorStatus,
    DateTime? mentorSince,
    bool? programCompleted,
    DateTime? programCompletedAt,
    int? currentWeek,
    int? currentDay,
    String? currentLessonId,
    int? completedLessons,
    int? totalLessonsCompleted,
    double? programProgress,
    DateTime? progressStartedAt,
    DateTime? progressUpdatedAt,
    int? dayStreak,
    int? badges,
  }) {
    return UserModel(
      acceptedTerms: acceptedTerms ?? this.acceptedTerms,
      acceptedTermsAt: acceptedTermsAt ?? this.acceptedTermsAt,
      ageGroup: ageGroup ?? this.ageGroup,
      createdAt: createdAt ?? this.createdAt,
      failedVerificationAttempts:
          failedVerificationAttempts ?? this.failedVerificationAttempts,
      fullName: fullName ?? this.fullName,
      journeyType: journeyType ?? this.journeyType,
      language: language ?? this.language,
      country: country ?? this.country,
      passwordHash: passwordHash ?? this.passwordHash,
      role: role ?? this.role,
      salt: salt ?? this.salt,
      securityAnswers: securityAnswers ?? this.securityAnswers,
      username: username ?? this.username,
      usernameLower: usernameLower ?? this.usernameLower,
      verificationBlockedUntil:
          verificationBlockedUntil ?? this.verificationBlockedUntil,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      isActive: isActive ?? this.isActive,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      mentorId: mentorId ?? this.mentorId,
      mentorName: mentorName ?? this.mentorName,
      isMentor: isMentor ?? this.isMentor,
      mentorStatus: mentorStatus ?? this.mentorStatus,
      mentorSince: mentorSince ?? this.mentorSince,
      programCompleted: programCompleted ?? this.programCompleted,
      programCompletedAt: programCompletedAt ?? this.programCompletedAt,
      currentWeek: currentWeek ?? this.currentWeek,
      currentDay: currentDay ?? this.currentDay,
      currentLessonId: currentLessonId ?? this.currentLessonId,
      completedLessons: completedLessons ?? this.completedLessons,
      totalLessonsCompleted:
          totalLessonsCompleted ?? this.totalLessonsCompleted,
      programProgress: programProgress ?? this.programProgress,
      progressStartedAt: progressStartedAt ?? this.progressStartedAt,
      progressUpdatedAt: progressUpdatedAt ?? this.progressUpdatedAt,
      dayStreak: dayStreak ?? this.dayStreak,
      badges: badges ?? this.badges,
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }

  static dynamic _dateTimeToTimestamp(DateTime? dateTime) {
    if (dateTime == null) return null;
    return Timestamp.fromDate(dateTime);
  }
}
