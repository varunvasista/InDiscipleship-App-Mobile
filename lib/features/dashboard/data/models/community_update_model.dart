import 'package:cloud_firestore/cloud_firestore.dart';

class CommunityUpdateModel {
  final String title;
  final String description;
  final DateTime timestamp;
  final String type;
  final String category;
  final String iconType;
  final String? contentKey;

  CommunityUpdateModel({
    required this.title,
    required this.description,
    required this.timestamp,
    required this.type,
    required this.category,
    required this.iconType,
    this.contentKey,
  });

  factory CommunityUpdateModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return CommunityUpdateModel(
      title: data['title'] as String? ?? 'Update',
      description: data['description'] as String? ?? '',
      timestamp: data['timestamp'] is Timestamp
          ? (data['timestamp'] as Timestamp).toDate()
          : DateTime.now(),
      type: data['type'] as String? ?? 'event',
      category: data['category'] as String? ?? 'Community',
      iconType: data['iconType'] as String? ?? 'event',
      contentKey: data['contentKey'] as String?,
    );
  }
}
