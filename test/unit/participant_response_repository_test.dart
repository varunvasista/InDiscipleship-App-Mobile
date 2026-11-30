import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/features/lesson_flow/challenge/data/models/participant_response_model.dart';
import 'package:indiscipleship/features/lesson_flow/challenge/data/repositories/participant_response_repository.dart';
import 'package:indiscipleship/features/lesson_flow/challenge/presentation/widgets/participant_response_card.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late ParticipantResponseRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = ParticipantResponseRepository(firestore: firestore);
  });

  ParticipantResponseModel responseModel(ParticipantResponse response) {
    final now = DateTime.now();
    return ParticipantResponseModel(
      id: 'family1_lesson1_disciple1',
      familyId: 'family1',
      lessonId: 'lesson1',
      week: 1,
      day: 1,
      stage: 'challenge',
      discipleId: 'disciple1',
      discipleName: 'Disciple One',
      response: response,
      reflection: '',
      submittedAt: now,
      updatedAt: now,
    );
  }

  test('saves and reads the selected participant response field', () async {
    await repository.saveResponse(responseModel(ParticipantResponse.yes));

    final document = await firestore
        .collection('lesson_participant_responses')
        .doc('family1_lesson1_disciple1')
        .get();
    expect(document.data()!['response'], 'yes');

    final saved = await repository.getDiscipleResponse(
      familyId: 'family1',
      lessonId: 'lesson1',
      discipleId: 'disciple1',
    );
    expect(saved?.response, ParticipantResponse.yes);

    final streamed = await repository
        .watchDiscipleResponse(
          familyId: 'family1',
          lessonId: 'lesson1',
          discipleId: 'disciple1',
        )
        .first;
    expect(streamed?.response, ParticipantResponse.yes);
  });

  test('does not save an empty participant response', () async {
    await expectLater(
      repository.saveResponse(responseModel(ParticipantResponse.none)),
      throwsArgumentError,
    );

    final document = await firestore
        .collection('lesson_participant_responses')
        .doc('family1_lesson1_disciple1')
        .get();
    expect(document.exists, isFalse);
  });

  test('saves a response for a student without an assigned family', () async {
    final response = responseModel(ParticipantResponse.maybe).copyWith(
      id: ParticipantResponseRepository.documentIdFor(
        familyId: '',
        lessonId: 'lesson1',
        discipleId: 'disciple1',
      ),
      familyId: '',
    );

    await repository.saveResponse(response);

    final saved = await repository.getDiscipleResponse(
      familyId: '',
      lessonId: 'lesson1',
      discipleId: 'disciple1',
    );
    expect(saved?.response, ParticipantResponse.maybe);
  });

  test(
      'family response stream returns saved responses for that family and lesson',
      () async {
    final first = responseModel(ParticipantResponse.yes);
    final second = responseModel(ParticipantResponse.no).copyWith(
      id: 'family2_lesson1_disciple2',
      familyId: 'family2',
      discipleId: 'disciple2',
    );
    final otherLesson = responseModel(ParticipantResponse.maybe).copyWith(
      id: 'family1_lesson2_disciple3',
      lessonId: 'lesson2',
      discipleId: 'disciple3',
    );
    await repository.saveResponse(first);
    await repository.saveResponse(second);
    await repository.saveResponse(otherLesson);

    final responses = await repository
        .watchFamilyResponses(familyId: 'family1', lessonId: 'lesson1')
        .first;

    expect(responses, hasLength(1));
    expect(responses.single.discipleId, 'disciple1');
    expect(responses.single.response, ParticipantResponse.yes);
  });
}
