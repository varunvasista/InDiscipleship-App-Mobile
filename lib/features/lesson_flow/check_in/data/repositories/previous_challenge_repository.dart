import 'package:cloud_firestore/cloud_firestore.dart';

class PreviousChallengeRepository {
  PreviousChallengeRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('previous_challenge_followups');

  String _documentId({
    required String familyId,
    required String lessonId,
    required int week,
    required int day,
    required String memberId,
  }) {
    // Length prefixes prevent collisions if an ID contains underscores.
    String part(String value) => '${value.length}:$value';

    return '${part(familyId)}_${part(lessonId)}_'
        '${week}_${day}_${part(memberId)}';
  }

  Future<Map<String, String>> loadStatuses({
    required String familyId,
    required String lessonId,
    required int week,
    required int day,
  }) async {
    final snapshot = await _collection
        .where('familyId', isEqualTo: familyId)
        .where('lessonId', isEqualTo: lessonId)
        .where('week', isEqualTo: week)
        .where('day', isEqualTo: day)
        .get();

    final result = <String, String>{};

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final memberId = data['memberId'];
      final status = data['status'];

      if (memberId is String &&
          (status == 'completed' || status == 'notCompleted')) {
        result[memberId] = status as String;
      }
    }

    return result;
  }

  Future<void> saveStatus({
    required String familyId,
    required String lessonId,
    required int week,
    required int day,
    required String memberId,
    required String status,
    required String updatedBy,
  }) async {
    if (status != 'completed' && status != 'notCompleted') {
      throw ArgumentError.value(status, 'status', 'Invalid challenge status');
    }

    if (updatedBy.trim().isEmpty) {
      throw ArgumentError('A valid mentor ID is required.');
    }

    final id = _documentId(
      familyId: familyId,
      lessonId: lessonId,
      week: week,
      day: day,
      memberId: memberId,
    );

    await _collection.doc(id).set({
      'familyId': familyId,
      'lessonId': lessonId,
      'week': week,
      'day': day,
      'memberId': memberId,
      'status': status,
      'updatedBy': updatedBy,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
