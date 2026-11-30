import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/features/auth/data/security_questions_repository.dart';

void main() {
  test('returns only the first two security questions by configured order',
      () async {
    final firestore = FakeFirebaseFirestore();
    await firestore
        .collection('security_questions')
        .doc('default_questions')
        .set({
      'questions': [
        {'id': 3, 'key': 'security_q3', 'order': 3},
        {'id': 2, 'key': 'security_q2', 'order': 2},
        {'id': 1, 'key': 'security_q1', 'order': 1},
        {'id': 4, 'key': 'security_q4', 'order': 4},
      ],
    });

    final questions = await SecurityQuestionsRepository(firestore: firestore)
        .fetchSecurityQuestions();

    expect(questions, hasLength(2));
    expect(questions.map((question) => question.order), [1, 2]);
    expect(questions.map((question) => question.key), [
      'security_q1',
      'security_q2',
    ]);
  });
}
