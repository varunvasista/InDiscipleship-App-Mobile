import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfileModel {
  final String uid;
  final String fullName;
  final String username;
  final String language;

  final String journeyType;
  final String country;
  final String role;
  final String userType;

  final String availabilityStatus;
  final DateTime? availabilityUpdatedAt;
  final DateTime updatedAt;
  final bool isActive;
  final List<String>? fcmTokens;

  final bool mentorConnected;
  final String? mentorId;
  final String? mentorName;
  final String? mentorRequestStatus;
  final String? elijahFamilyId;
  final String? profileImageUrl;
  final int currentWeek;
  final int currentDay;
  final int weeksCompleted;

  bool get isMentorControlled =>
      mentorConnected && elijahFamilyId != null && elijahFamilyId!.isNotEmpty;

  final bool hasCompletedJourney;
  final bool mentorAvailable;
  final bool mentorAcceptanceSeen;
  final bool mentorProfileCompleted;
  final int disciplesMentored;
  final int familiesConnected;
  final int activeDisciplesCount;
  final int activeFamiliesCount;
  final double mentorRating;
  final int currentDiscipleCount;
  final int maxDiscipleCapacity;
  final DateTime? mentorJoinedAt;

  UserProfileModel({
    this.uid = '',
    required this.fullName,
    required this.username,
    required this.language,
    required this.journeyType,
    this.country = '',
    this.role = 'disciple',
    this.userType = 'disciple',
    this.availabilityStatus = 'offline',
    this.availabilityUpdatedAt,
    this.mentorConnected = false,
    this.mentorId,
    this.mentorName,
    this.mentorRequestStatus,
    this.elijahFamilyId,
    this.profileImageUrl,
    this.currentWeek = 1,
    this.currentDay = 1,
    this.weeksCompleted = 0,
    this.hasCompletedJourney = false,
    this.mentorAvailable = false,
    this.mentorAcceptanceSeen = true,
    this.mentorProfileCompleted = false,
    this.disciplesMentored = 0,
    this.familiesConnected = 0,
    this.activeDisciplesCount = 0,
    this.activeFamiliesCount = 0,
    this.mentorRating = 0.0,
    this.currentDiscipleCount = 0,
    this.maxDiscipleCapacity = 12,
    this.mentorJoinedAt,
    this.isActive = true,
    this.fcmTokens,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory UserProfileModel.fromFirestore(Map<String, dynamic>? data) {
    if (data == null) {
      return UserProfileModel(
        uid: '',
        fullName: 'Guest',
        username: 'Guest',
        language: 'English',
        journeyType: '', // Fallback
        country: '',
        role: 'disciple',
        userType: 'disciple',
        availabilityStatus: 'offline',
        mentorConnected: false,
        isActive: true,
      );
    }

    final timestamp = data['availabilityUpdatedAt'] as Timestamp?;
    final mentorJoinedAtTimestamp = data['mentorJoinedAt'] as Timestamp?;
    final updatedAtTimestamp = data['updatedAt'] as Timestamp?;

    return UserProfileModel(
      uid: data['uid'] as String? ?? '',
      fullName: data['fullName'] as String? ?? 'Guest',
      username: data['username'] as String? ?? 'Guest',
      language: data['language'] as String? ?? 'English',
      journeyType: data['journeyType'] as String? ?? '',
      country: data['country'] as String? ?? '',
      role: data['role'] as String? ?? 'disciple',
      userType: data['userType'] as String? ?? 'disciple',
      availabilityStatus: data['availabilityStatus'] as String? ?? 'offline',
      availabilityUpdatedAt: timestamp?.toDate(),
      mentorConnected: data['mentorConnected'] as bool? ?? false,
      mentorId: data['mentorId'] as String?,
      mentorName: data['mentorName'] as String?,
      mentorRequestStatus: data['mentorRequestStatus'] as String?,
      elijahFamilyId: data['elijahFamilyId'] as String?,
      profileImageUrl: data['profileImageUrl'] as String?,
      currentWeek: data['currentWeek'] as int? ?? 1,
      currentDay: data['currentDay'] as int? ?? 1,
      weeksCompleted: data['weeksCompleted'] as int? ?? 0,
      hasCompletedJourney: data['hasCompletedJourney'] as bool? ?? false,
      mentorAvailable: data['mentorAvailable'] as bool? ?? false,
      mentorAcceptanceSeen: data['mentorAcceptanceSeen'] as bool? ?? true,
      mentorProfileCompleted: data['mentorProfileCompleted'] as bool? ?? false,
      disciplesMentored: data['disciplesMentored'] as int? ?? 0,
      familiesConnected: data['familiesConnected'] as int? ?? 0,
      activeDisciplesCount: data['activeDisciplesCount'] as int? ?? 0,
      activeFamiliesCount: data['activeFamiliesCount'] as int? ?? 0,
      mentorRating: (data['mentorRating'] as num?)?.toDouble() ?? 0.0,
      currentDiscipleCount: data['currentDiscipleCount'] as int? ?? 0,
      maxDiscipleCapacity: data['maxDiscipleCapacity'] as int? ?? 12,
      mentorJoinedAt: mentorJoinedAtTimestamp?.toDate(),
      isActive: data['isActive'] as bool? ?? true,
      fcmTokens: (data['fcmTokens'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      updatedAt: updatedAtTimestamp?.toDate() ?? DateTime.now(),
    );
  }
}
