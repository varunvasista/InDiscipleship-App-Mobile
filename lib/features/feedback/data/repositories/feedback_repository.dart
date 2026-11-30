import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/feedback_submission.dart';

class FeedbackRepository {
  FeedbackRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _feedback =>
      _firestore.collection('feedback');

  Future<String> submitFeedback(FeedbackSubmission submission) async {
    if (submission.uid.trim().isEmpty ||
        submission.name.trim().isEmpty ||
        submission.username.trim().isEmpty) {
      throw ArgumentError('Feedback must include the signed-in user identity.');
    }
    if (submission.rating < 1 || submission.rating > 5) {
      throw ArgumentError.value(
        submission.rating,
        'rating',
        'Must be between 1 and 5.',
      );
    }
    if (submission.message.trim().isEmpty) {
      throw ArgumentError.value(
        submission.message,
        'message',
        'Feedback cannot be empty.',
      );
    }

    final feedbackRef = _feedback.doc();
    await feedbackRef.set(
      submission.toFirestore(
        feedbackId: feedbackRef.id,
        createdAt: FieldValue.serverTimestamp(),
      ),
    );
    return feedbackRef.id;
  }
}
