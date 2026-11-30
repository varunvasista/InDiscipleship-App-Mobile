import 'package:cloud_firestore/cloud_firestore.dart';

enum AttendanceStatus {
  unmarked,
  present,
  absent,
}

enum AttendanceDocumentStatus {
  draft,
  completed,
}

class DiscipleAttendanceRecord {
  final String discipleName;
  final AttendanceStatus status;
  final DateTime? markedAt;
   final bool? isPreviousChallenge;

  DiscipleAttendanceRecord({
    required this.discipleName,
    required this.status,
    this.markedAt,
        this.isPreviousChallenge,
  });

   factory DiscipleAttendanceRecord.fromMap(Map<String, dynamic> data) {
    return DiscipleAttendanceRecord(
      discipleName: data['discipleName'] as String? ?? 'Unknown',
      status: AttendanceStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => AttendanceStatus.unmarked,
      ),
      markedAt: _parseDateTime(data['markedAt']),
      isPreviousChallenge: data['isPreviousChallenge'] as bool?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'discipleName': discipleName,
      'status': status.name,
      'markedAt': _dateTimeToTimestamp(markedAt),
      'isPreviousChallenge': isPreviousChallenge,
    };
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return null;
  }

  static dynamic _dateTimeToTimestamp(DateTime? dateTime) {
    if (dateTime == null) return null;
    return Timestamp.fromDate(dateTime);
  }
}

class AttendanceCorrection {
  final String discipleId;
  final AttendanceStatus previousStatus;
  final AttendanceStatus newStatus;
  final DateTime updatedAt;
  final String updatedBy;
  final String? correctionReason;

  AttendanceCorrection({
    required this.discipleId,
    required this.previousStatus,
    required this.newStatus,
    required this.updatedAt,
    required this.updatedBy,
    this.correctionReason,
  });

  factory AttendanceCorrection.fromMap(Map<String, dynamic> data) {
    return AttendanceCorrection(
      discipleId: data['discipleId'] as String? ?? '',
      previousStatus: AttendanceStatus.values.firstWhere(
        (e) => e.name == data['previousStatus'],
        orElse: () => AttendanceStatus.unmarked,
      ),
      newStatus: AttendanceStatus.values.firstWhere(
        (e) => e.name == data['newStatus'],
        orElse: () => AttendanceStatus.unmarked,
      ),
      updatedAt: DiscipleAttendanceRecord._parseDateTime(data['updatedAt']) ??
          DateTime.now(),
      updatedBy: data['updatedBy'] as String? ?? '',
      correctionReason: data['correctionReason'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'discipleId': discipleId,
      'previousStatus': previousStatus.name,
      'newStatus': newStatus.name,
      'updatedAt': DiscipleAttendanceRecord._dateTimeToTimestamp(updatedAt),
      'updatedBy': updatedBy,
      if (correctionReason != null) 'correctionReason': correctionReason,
    };
  }
}

class FamilyAttendanceModel {
  final String id;
  final String familyId;
  final String familyName;
  final String lessonId;
  final int week;
  final int day;
  final AttendanceDocumentStatus status;
  final String markedBy;
  final String mentorName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final Map<String, DiscipleAttendanceRecord> records;
  final List<AttendanceCorrection> attendanceCorrections;

  FamilyAttendanceModel({
    required this.id,
    required this.familyId,
    required this.familyName,
    required this.lessonId,
    required this.week,
    required this.day,
    this.status = AttendanceDocumentStatus.draft,
    required this.markedBy,
    required this.mentorName,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    required this.records,
    this.attendanceCorrections = const [],
  });

  factory FamilyAttendanceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    final recordsMap = data['records'] as Map<String, dynamic>? ?? {};
    final parsedRecords = <String, DiscipleAttendanceRecord>{};
    recordsMap.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        parsedRecords[key] = DiscipleAttendanceRecord.fromMap(value);
      }
    });

    final correctionsList =
        data['attendanceCorrections'] as List<dynamic>? ?? [];
    final parsedCorrections = correctionsList
        .whereType<Map<String, dynamic>>()
        .map((e) => AttendanceCorrection.fromMap(e))
        .toList();

    return FamilyAttendanceModel(
      id: doc.id,
      familyId: data['familyId'] as String? ?? '',
      familyName: data['familyName'] as String? ?? '',
      lessonId: data['lessonId'] as String? ?? '',
      week: (data['week'] as num?)?.toInt() ?? 1,
      day: (data['day'] as num?)?.toInt() ?? 1,
      status: AttendanceDocumentStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => AttendanceDocumentStatus.draft,
      ),
      markedBy: data['markedBy'] as String? ?? '',
      mentorName: data['mentorName'] as String? ?? '',
      createdAt: DiscipleAttendanceRecord._parseDateTime(data['createdAt']) ??
          DateTime.now(),
      updatedAt: DiscipleAttendanceRecord._parseDateTime(data['updatedAt']) ??
          DateTime.now(),
      completedAt: DiscipleAttendanceRecord._parseDateTime(data['completedAt']),
      records: parsedRecords,
      attendanceCorrections: parsedCorrections,
    );
  }

  Map<String, dynamic> toFirestore() {
    final Map<String, dynamic> serializedRecords = {};
    records.forEach((key, value) {
      serializedRecords[key] = value.toMap();
    });

    return {
      'familyId': familyId,
      'familyName': familyName,
      'lessonId': lessonId,
      'week': week,
      'day': day,
      'status': status.name,
      'markedBy': markedBy,
      'mentorName': mentorName,
      'createdAt': DiscipleAttendanceRecord._dateTimeToTimestamp(createdAt),
      'updatedAt': DiscipleAttendanceRecord._dateTimeToTimestamp(updatedAt),
      'completedAt': DiscipleAttendanceRecord._dateTimeToTimestamp(completedAt),
      'records': serializedRecords,
      'attendanceCorrections':
          attendanceCorrections.map((c) => c.toMap()).toList(),
    };
  }

  FamilyAttendanceModel copyWith({
    String? id,
    String? familyId,
    String? familyName,
    String? lessonId,
    int? week,
    int? day,
    AttendanceDocumentStatus? status,
    String? markedBy,
    String? mentorName,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    Map<String, DiscipleAttendanceRecord>? records,
    List<AttendanceCorrection>? attendanceCorrections,
  }) {
    return FamilyAttendanceModel(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      familyName: familyName ?? this.familyName,
      lessonId: lessonId ?? this.lessonId,
      week: week ?? this.week,
      day: day ?? this.day,
      status: status ?? this.status,
      markedBy: markedBy ?? this.markedBy,
      mentorName: mentorName ?? this.mentorName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      records: records ?? this.records,
      attendanceCorrections:
          attendanceCorrections ?? this.attendanceCorrections,
    );
  }
}
