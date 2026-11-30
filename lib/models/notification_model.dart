import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String uid;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? scheduledAt;
  final DateTime? sentAt;
  final String? createdBy;
  final Map<String, dynamic>? data; // Structured payload
  final String contentKey; // Backwards compatibility field

  NotificationModel({
    required this.id,
    required this.uid,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.scheduledAt,
    this.sentAt,
    this.createdBy,
    this.data,
    this.contentKey = '',
  });

  // Alias getter for backwards compatibility with widgets using timestamp
  DateTime get timestamp => createdAt;

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    // Robust parsing for required date
    final createdTime = _parseDateTime(data['createdAt']) ??
        _parseDateTime(data['timestamp']) ??
        DateTime.now();

    // Robust type parsing
    final notificationType = data['notificationType'] as String? ??
        data['type'] as String? ??
        'broadcast';

    return NotificationModel(
      id: doc.id,
      uid: data['uid'] as String? ?? '',
      title: data['title'] as String? ?? '',
      message: data['message'] as String? ?? '',
      type: notificationType,
      isRead: data['isRead'] as bool? ?? false,
      createdAt: createdTime,
      scheduledAt: _parseDateTime(data['scheduledAt']),
      sentAt: _parseDateTime(data['sentAt']),
      createdBy: data['createdBy'] as String?,
      data: data['data'] as Map<String, dynamic>? ?? data,
      contentKey:
          data['contentKey'] as String? ?? data['title'] as String? ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'title': title,
      'message': message,
      'type': type,
      'notificationType': type, // For backwards compatibility
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
      if (scheduledAt != null) 'scheduledAt': Timestamp.fromDate(scheduledAt!),
      if (sentAt != null) 'sentAt': Timestamp.fromDate(sentAt!),
      if (createdBy != null) 'createdBy': createdBy,
      if (data != null) 'data': data,
      'contentKey': contentKey.isNotEmpty ? contentKey : title,
    };
  }

  NotificationModel copyWith({
    String? id,
    String? uid,
    String? title,
    String? message,
    String? type,
    bool? isRead,
    DateTime? createdAt,
    DateTime? scheduledAt,
    DateTime? sentAt,
    String? createdBy,
    Map<String, dynamic>? data,
    String? contentKey,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      sentAt: sentAt ?? this.sentAt,
      createdBy: createdBy ?? this.createdBy,
      data: data ?? this.data,
      contentKey: contentKey ?? this.contentKey,
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }
}
