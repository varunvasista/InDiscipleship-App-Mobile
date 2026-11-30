import 'package:cloud_firestore/cloud_firestore.dart';

class DiscipleDetailsModel {
  final String uid;
  final String fullName;
  final String? profileImageUrl;
  final String email;
  final String? country;
  final String? language;
  final int currentWeek;
  final int currentDay;
  final String? currentLesson;
  final double completionPercentage;
  final String? mentorId;
  final bool mentorConnected;
  final String? elijahFamilyId;
  final String? elijahFamilyName;
  final DateTime? lastAppOpenAt;

  const DiscipleDetailsModel({
    required this.uid,
    required this.fullName,
    this.profileImageUrl,
    required this.email,
    this.country,
    this.language,
    required this.currentWeek,
    required this.currentDay,
    this.currentLesson,
    required this.completionPercentage,
    this.mentorId,
    required this.mentorConnected,
    this.elijahFamilyId,
    this.elijahFamilyName,
    this.lastAppOpenAt,
  });

  factory DiscipleDetailsModel.fromFirestore(
    Map<String, dynamic> data,
    String documentId, {
    String? familyName,
  }) {
    return DiscipleDetailsModel(
      uid: documentId,
      fullName: data['fullName'] as String? ?? 'Unknown',
      profileImageUrl: data['profileImageUrl'] as String?,
      email: data['email'] as String? ?? '',
      country: data['country'] as String?,
      language: data['language'] as String?,
      currentWeek: data['currentWeek'] as int? ?? 1,
      currentDay: data['currentDay'] as int? ?? 1,
      currentLesson: data['currentLesson'] as String?,
      completionPercentage: data.containsKey('completionPercentage')
          ? (data['completionPercentage'] as num).toDouble() * 100
          : (data['weeksCompleted'] as num? ?? 0).toDouble() / 52.0 * 100,
      mentorId: data['mentorId'] as String?,
      mentorConnected: data['mentorConnected'] as bool? ?? false,
      elijahFamilyId: data['elijahFamilyId'] as String?,
      elijahFamilyName: familyName,
      lastAppOpenAt: data['lastAppOpenAt'] != null
          ? (data['lastAppOpenAt'] as Timestamp).toDate()
          : null,
    );
  }
}
