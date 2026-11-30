import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/security_question.dart';

class SecurityQuestionsRepository {
  final FirebaseFirestore _firestore;

  SecurityQuestionsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('security_questions');

  Future<List<SecurityQuestion>> fetchSecurityQuestions() async {
    final docSnapshot = await _collection.doc('default_questions').get();

    if (!docSnapshot.exists) {
      return [];
    }

    final data = docSnapshot.data();
    if (data == null || !data.containsKey('questions')) {
      return [];
    }

    final questionsList = data['questions'] as List<dynamic>;

    final questions = questionsList
        .map((q) => SecurityQuestion.fromJson(q as Map<String, dynamic>))
        .toList();

    // Ensure questions are always returned sorted by order
    questions.sort((a, b) => a.order.compareTo(b.order));

    return questions.take(2).toList();
  }
}
