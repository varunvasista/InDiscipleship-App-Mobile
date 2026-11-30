import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:indiscipleship/features/lesson_flow/challenge/presentation/widgets/participant_response_card.dart';

class ParticipantResponseModel {
  final String id;
  final String familyId;
  final String lessonId;
  final int week;
  final int day;
  final String stage;
  final String discipleId;
  final String discipleName;
  final ParticipantResponse response;
  final String reflection;
  final DateTime submittedAt;
  final DateTime updatedAt;

  const ParticipantResponseModel({
    required this.id,
    required this.familyId,
    required this.lessonId,
    required this.week,
    required this.day,
    required this.stage,
    required this.discipleId,
    required this.discipleName,
    required this.response,
    required this.reflection,
    required this.submittedAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'familyId': familyId,
      'lessonId': lessonId,
      'week': week,
      'day': day,
      'stage': stage,
      'discipleId': discipleId,
      'discipleName': discipleName,
      'response': response.name,
      'reflection': reflection,
      'submittedAt': Timestamp.fromDate(submittedAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory ParticipantResponseModel.fromMap(
      String id, Map<String, dynamic> map) {
    return ParticipantResponseModel(
      id: id,
      familyId: map['familyId'] as String? ?? '',
      lessonId: map['lessonId'] as String? ?? '',
      week: map['week'] as int? ?? 1,
      day: map['day'] as int? ?? 1,
      stage: map['stage'] as String? ?? 'challenge',
      discipleId: map['discipleId'] as String? ?? '',
      discipleName: map['discipleName'] as String? ?? '',
      response: _parseResponse(map['response'] as String?),
      reflection: map['reflection'] as String? ?? '',
      submittedAt:
          (map['submittedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  static ParticipantResponse _parseResponse(String? value) {
    switch (value) {
      case 'yes':
        return ParticipantResponse.yes;
      case 'maybe':
        return ParticipantResponse.maybe;
      case 'no':
        return ParticipantResponse.no;
      default:
        return ParticipantResponse.none;
    }
  }

  ParticipantResponseModel copyWith({
    String? id,
    String? familyId,
    String? lessonId,
    int? week,
    int? day,
    String? stage,
    String? discipleId,
    String? discipleName,
    ParticipantResponse? response,
    String? reflection,
    DateTime? submittedAt,
    DateTime? updatedAt,
  }) {
    return ParticipantResponseModel(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      lessonId: lessonId ?? this.lessonId,
      week: week ?? this.week,
      day: day ?? this.day,
      stage: stage ?? this.stage,
      discipleId: discipleId ?? this.discipleId,
      discipleName: discipleName ?? this.discipleName,
      response: response ?? this.response,
      reflection: reflection ?? this.reflection,
      submittedAt: submittedAt ?? this.submittedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
