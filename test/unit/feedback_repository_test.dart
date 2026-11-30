import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/features/feedback/data/models/feedback_submission.dart';
import 'package:indiscipleship/features/feedback/data/repositories/feedback_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late FeedbackRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FeedbackRepository(firestore: firestore);
  });

  test('saves feedback with its id, user details, and timestamp', () async {
    const submission = FeedbackSubmission(
      uid: 'firebase-user-id',
      name: 'Test Disciple',
      username: 'testdisciple',
      rating: 5,
      category: FeedbackCategory.appExperience,
      categoryLabel: 'App experience',
      message: 'The app is easy to use.',
    );

    final feedbackId = await repository.submitFeedback(submission);
    final snapshot =
        await firestore.collection('feedback').doc(feedbackId).get();
    final data = snapshot.data()!;

    expect(feedbackId, isNotEmpty);
    expect(data['feedbackId'], feedbackId);
    expect(data['uid'], 'firebase-user-id');
    expect(data['name'], 'Test Disciple');
    expect(data['username'], 'testdisciple');
    expect(data['rating'], 5);
    expect(data['category'], 'app_experience');
    expect(data['categoryLabel'], 'App experience');
    expect(data['message'], 'The app is easy to use.');
    expect(data['createdAt'], isA<Timestamp>());
  });

  test('rejects invalid ratings before writing feedback', () async {
    const submission = FeedbackSubmission(
      uid: 'firebase-user-id',
      name: 'Test Disciple',
      username: 'testdisciple',
      rating: 0,
      category: FeedbackCategory.appExperience,
      categoryLabel: 'App experience',
      message: 'The app is easy to use.',
    );

    await expectLater(
      repository.submitFeedback(submission),
      throwsArgumentError,
    );
    expect((await firestore.collection('feedback').get()).docs, isEmpty);
  });
}
