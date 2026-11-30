import 'package:cloud_firestore/cloud_firestore.dart';

class MentorDetailsModel {
  final String uid;
  final String? profileImageUrl;
  final String fullName;
  final String title;
  final String aboutYourself;
  final List<String> languages;
  final int yearsOfExperience;
  final String country;
  final List<String> dailyAvailableTimings;
  final int disciplesMentored;
  final int familiesConnected;
  final int weeksCompleted;
  final bool mentorAvailable;
  final bool mentorProfileCompleted;
  final bool isOnline;
  final bool isActive;

  MentorDetailsModel({
    required this.uid,
    this.profileImageUrl,
    required this.fullName,
    required this.title,
    required this.aboutYourself,
    required this.languages,
    required this.yearsOfExperience,
    required this.country,
    required this.dailyAvailableTimings,
    required this.disciplesMentored,
    required this.familiesConnected,
    required this.weeksCompleted,
    required this.mentorAvailable,
    required this.mentorProfileCompleted,
    required this.isOnline,
    required this.isActive,
  });

  factory MentorDetailsModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final profileMap = data['mentorProfile'] as Map<String, dynamic>? ?? {};

    // Some fields might be top level or in mentorProfile
    final availabilityStatus =
        (data['availabilityStatus'] as String? ?? '').trim().toLowerCase();

    return MentorDetailsModel(
      uid: doc.id,
      profileImageUrl: data['profileImageUrl'] as String?,
      fullName: data['fullName'] as String? ?? 'Mentor',
      title: profileMap['title'] as String? ??
          data['title'] as String? ??
          'Mentor',
      aboutYourself: profileMap['aboutYourself'] as String? ?? '',
      languages: (data['languages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          (profileMap['languages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      yearsOfExperience: profileMap['yearsOfExperience'] as int? ??
          data['yearsOfExperience'] as int? ??
          0,
      country:
          profileMap['country'] as String? ?? data['country'] as String? ?? '',
      dailyAvailableTimings:
          (profileMap['dailyAvailableTimings'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [],
      disciplesMentored: data['disciplesMentored'] as int? ?? 0,
      familiesConnected: data['familiesConnected'] as int? ?? 0,
      weeksCompleted: data['weeksCompleted'] as int? ?? 0,
      mentorAvailable: data['mentorAvailable'] as bool? ?? true,
      mentorProfileCompleted: data['mentorProfileCompleted'] as bool? ?? true,
      isOnline: availabilityStatus == 'online',
      isActive: data['isActive'] as bool? ?? true,
    );
  }
}
