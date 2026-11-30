import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/participant_response_repository.dart';
import '../data/models/participant_response_model.dart';

final participantResponseRepositoryProvider =
    Provider<ParticipantResponseRepository>((ref) {
  return ParticipantResponseRepository();
});

// Key format: "familyId|lessonId|discipleId"
final discipleResponseStreamProvider =
    StreamProvider.family<ParticipantResponseModel?, String>((ref, key) {
  final parts = key.split('|');
  if (parts.length != 3 || parts.any((part) => part.isEmpty)) {
    return Stream.error(
        ArgumentError.value(key, 'key', 'Invalid response key'));
  }
  return ref.watch(participantResponseRepositoryProvider).watchDiscipleResponse(
        familyId: parts[0],
        lessonId: parts[1],
        discipleId: parts[2],
      );
});
