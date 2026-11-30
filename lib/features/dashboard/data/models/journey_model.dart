import 'package:cloud_firestore/cloud_firestore.dart';

class JourneyModel {
  final String title;
  final String description;
  final int week;
  final int day;
  final int estimatedMinutes;
  final String? contentKey;

  JourneyModel({
    required this.title,
    required this.description,
    required this.week,
    required this.day,
    required this.estimatedMinutes,
    this.contentKey,
  });

  factory JourneyModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return JourneyModel(
      title: data['title'] as String? ?? 'Untitled Journey',
      description:
          data['description'] as String? ?? 'No description available.',
      week: data['week'] as int? ?? 1,
      day: data['day'] as int? ?? 1,
      estimatedMinutes: data['estimatedMinutes'] as int? ?? 15,
      contentKey: data['contentKey'] as String?,
    );
  }
}
