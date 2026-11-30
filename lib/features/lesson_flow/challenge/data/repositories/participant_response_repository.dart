import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:indiscipleship/features/lesson_flow/challenge/presentation/widgets/participant_response_card.dart';

import '../models/participant_response_model.dart';

class ParticipantResponseRepository {
  final FirebaseFirestore _firestore;
  static const String _collectionName = 'lesson_participant_responses';

  ParticipantResponseRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static String documentIdFor({
    required String familyId,
    required String lessonId,
    required String discipleId,
  }) =>
      '${familyId}_${lessonId}_$discipleId';

  Future<void> saveResponse(ParticipantResponseModel response) async {
    if (response.response == ParticipantResponse.none) {
      throw ArgumentError('A participant must select a response.');
    }

    try {
      await _firestore
          .collection(_collectionName)
          .doc(response.id)
          .set(response.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saving participant response: $e');
      rethrow;
    }
  }

  Future<ParticipantResponseModel?> getDiscipleResponse({
    required String familyId,
    required String lessonId,
    required String discipleId,
  }) async {
    final docId = documentIdFor(
      familyId: familyId,
      lessonId: lessonId,
      discipleId: discipleId,
    );
    final snapshot =
        await _firestore.collection(_collectionName).doc(docId).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    return ParticipantResponseModel.fromMap(snapshot.id, data);
  }

  Stream<ParticipantResponseModel?> watchDiscipleResponse({
    required String familyId,
    required String lessonId,
    required String discipleId,
  }) {
    final docId = documentIdFor(
      familyId: familyId,
      lessonId: lessonId,
      discipleId: discipleId,
    );
    return _firestore
        .collection(_collectionName)
        .doc(docId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) return null;
      return ParticipantResponseModel.fromMap(snapshot.id, snapshot.data()!);
    });
  }

  Stream<List<ParticipantResponseModel>> watchFamilyResponses({
    required String familyId,
    required String lessonId,
  }) {
    return _firestore
        .collection(_collectionName)
        .where('familyId', isEqualTo: familyId)
        .where('lessonId', isEqualTo: lessonId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ParticipantResponseModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }
}
