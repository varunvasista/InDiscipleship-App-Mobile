import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/legal/data/repositories/privacy_policy_repository.dart';

final privacyPolicyRepositoryProvider = Provider<PrivacyPolicyRepository>(
  (ref) => PrivacyPolicyRepository(),
);

final legalContentProvider =
    StreamProvider.family<String?, String>((ref, documentId) {
  return ref
      .watch(privacyPolicyRepositoryProvider)
      .watchPublishedContent(documentId);
});
