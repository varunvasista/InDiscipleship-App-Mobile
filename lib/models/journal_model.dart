import 'package:cloud_firestore/cloud_firestore.dart';

class JournalModel {
  final String id;
  final String uid;
  final int week;
  final int day;
  final String reflection;
  final String type;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  JournalModel({
    required this.id,
    required this.uid,
    required this.week,
    required this.day,
    required this.reflection,
    this.type = 'general',
    this.createdAt,
    this.updatedAt,
  });

  factory JournalModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return JournalModel(
      id: doc.id,
      uid: data['uid'] as String? ?? '',
      week: (data['week'] as num?)?.toInt() ?? 1,
      day: (data['day'] as num?)?.toInt() ?? 1,
      reflection: data['reflection'] as String? ?? '',
      type: data['type'] as String? ?? 'general',
      createdAt: _parseDateTime(data['createdAt']),
      updatedAt: _parseDateTime(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'week': week,
      'day': day,
      'reflection': reflection,
      'type': type,
      'createdAt': _dateTimeToTimestamp(createdAt),
      'updatedAt': _dateTimeToTimestamp(updatedAt),
    };
  }

  JournalModel copyWith({
    String? id,
    String? uid,
    int? week,
    int? day,
    String? reflection,
    String? type,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return JournalModel(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      week: week ?? this.week,
      day: day ?? this.day,
      reflection: reflection ?? this.reflection,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
