import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class LessonModel {
  final String lessonId;
  final int week;
  final int day;
  final String lessonTitle;
  final String topic;
  final String chapterVideoLink;
  final String bibleVerse;
  // final String verseOfTheDay;
  final List<String> keyBibleReferences;
  final List<String> connect;
  final List<String> discover;
  final List<String> challenge;
  final List<String> stillThirsty;
  final int estimatedMinutes;
  final bool isPublished;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy;
  final String updatedBy;

  const LessonModel({
    required this.lessonId,
    required this.week,
    required this.day,
    required this.lessonTitle,
    required this.topic,
    this.chapterVideoLink = '',
    required this.bibleVerse,
    // this.verseOfTheDay = '',
    required this.keyBibleReferences,
    required this.connect,
    required this.discover,
    required this.challenge,
    required this.stillThirsty,
    required this.estimatedMinutes,
    required this.isPublished,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    required this.updatedBy,
  });

  factory LessonModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return LessonModel(
      lessonId: data['lessonId'] ?? '',
      week: data['week']?.toInt() ?? 1,
      day: data['day']?.toInt() ?? 1,
      lessonTitle: data['title'] ?? data['lessonTitle'] ?? '',
      topic: data['topic'] ?? '',
      chapterVideoLink: _readText(data['chapterVideoLink']),
      bibleVerse: _readText(data['bibleVerse']),
      // verseOfTheDay: data.containsKey('verseOfTheDay')
      //       ? _readText(data['verseOfTheDay'])
      //       : '',
      keyBibleReferences: List<String>.from(data['keyBibleReferences'] ?? []),
      connect: List<String>.from(data['connect'] ?? []),
      discover: List<String>.from(data['discover'] ?? []),
      challenge: List<String>.from(data['challenge'] ?? []),
      stillThirsty: List<String>.from(data['stillThirsty'] ?? []),
      estimatedMinutes: data['estimatedMinutes']?.toInt() ?? 15,
      isPublished: data['isPublished'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdBy: data['createdBy'] ?? '',
      updatedBy: data['updatedBy'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'lessonId': lessonId,
      'week': week,
      'day': day,
      'lessonTitle': lessonTitle,
      'topic': topic,
      'chapterVideoLink': chapterVideoLink,
      'bibleVerse': bibleVerse,
      // 'verseOfTheDay': verseOfTheDay,
      'keyBibleReferences': keyBibleReferences,
      'connect': connect,
      'discover': discover,
      'challenge': challenge,
      'stillThirsty': stillThirsty,
      'estimatedMinutes': estimatedMinutes,
      'isPublished': isPublished,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'createdBy': createdBy,
      'updatedBy': updatedBy,
    };
  }

  static String _readText(dynamic value) {
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.startsWith('[') || trimmed.startsWith('{')) {
        try {
          return _readText(jsonDecode(trimmed));
        } on FormatException {
          return value;
        }
      }
      return value;
    }
    if (value is Map) {
      final insert = value['insert'];
      if (insert is String) return insert;
      final text = value['text'];
      if (text is String) return text;
      return '';
    }
    if (value is Iterable) {
      return value.map(_readText).join();
    }
    return '';
  }
}
