import 'package:cloud_firestore/cloud_firestore.dart';

class Journal {
  final String id;
  final String uid;
  final int week;
  final int day;
  final String reflection;
  final DateTime createdAt;
  final DateTime updatedAt;

  Journal({
    required this.id,
    required this.uid,
    required this.week,
    required this.day,
    required this.reflection,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Journal.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Journal(
      id: doc.id,
      uid: data['uid'] ?? '',
      week: data['week'] ?? 1,
      day: data['day'] ?? 1,
      reflection: data['reflection'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'week': week,
      'day': day,
      'reflection': reflection,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
