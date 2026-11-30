import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/previous_challenge_repository.dart';

final previousChallengeRepositoryProvider =
    Provider<PreviousChallengeRepository>((ref) {
  return PreviousChallengeRepository(
    FirebaseFirestore.instance,
  );
});
