import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/features/legal/data/repositories/privacy_policy_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late PrivacyPolicyRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = PrivacyPolicyRepository(firestore: firestore);
  });

  test('reads and extracts published editor content from settings/privacy',
      () async {
    await firestore.collection('settings').doc('privacy').set({
      'content':
          '[{"insert":"Privacy Policy\\n"},{"insert":"Your data matters."}]',
      'draftContent': '[{"insert":"Unpublished draft"}]',
    });

    await expectLater(
      repository.watchPublishedPolicy().first,
      completion('Privacy Policy\nYour data matters.'),
    );
  });

  test('returns null when the policy document has no content', () async {
    await firestore.collection('settings').doc('privacy').set({
      'draftContent': '[{"insert":"Draft only"}]',
    });

    await expectLater(
      repository.watchPublishedPolicy().first,
      completion(isNull),
    );
  });

  test('reads and extracts published content from settings/terms', () async {
    await firestore.collection('settings').doc('terms').set({
      'content': '[{"insert":"Terms and Conditions\\n"}]',
      'draftContent': '[{"insert":"Unpublished draft"}]',
    });

    await expectLater(
      repository.watchPublishedContent('terms').first,
      completion('Terms and Conditions\n'),
    );
  });
}
