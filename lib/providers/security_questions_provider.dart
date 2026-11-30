import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/data/security_questions_repository.dart';
import '../models/security_question.dart';

final securityQuestionsRepositoryProvider =
    Provider<SecurityQuestionsRepository>((ref) {
  return SecurityQuestionsRepository();
});

final securityQuestionsProvider =
    FutureProvider<List<SecurityQuestion>>((ref) async {
  final repository = ref.watch(securityQuestionsRepositoryProvider);
  return await repository.fetchSecurityQuestions();
});
