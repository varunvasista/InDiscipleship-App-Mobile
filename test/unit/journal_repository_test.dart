import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:indiscipleship/repositories/journal_repository.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late JournalRepository journalRepo;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    journalRepo = JournalRepository(firestore: fakeFirestore);
  });

  group('JournalRepository CRUD Tests', () {
    test('journal owner uses the authenticated mentor account when teaching',
        () {
      expect(
        journalOwnerUid(
          progressUid: 'mentor-teaching',
          isTeaching: true,
          currentUsername: 'Mentor.User',
        ),
        'mentor.user',
      );
      expect(
        journalOwnerUid(
          progressUid: 'disciple-firebase-id',
          isTeaching: false,
          currentUsername: 'disciple.user',
        ),
        'disciple.user',
      );
      expect(
        journalOwnerUid(
          progressUid: 'mentor-teaching',
          isTeaching: true,
          currentUsername: 'Disciple.User',
        ),
        'disciple.user',
      );
      expect(
        journalOwnerUid(
          progressUid: 'mentor-teaching',
          isTeaching: true,
          currentUsername: null,
        ),
        isNull,
      );
    });

    test('journal drafts are not scoped to a family', () {
      expect(
        journalRequiresFamilyScope(
          isTeaching: true,
          isMentorControlled: true,
          journeyType: 'with_mentor',
        ),
        isFalse,
      );
    });

    test('saveJournalDraft stores each lesson note by type and lesson day',
        () async {
      const noteTypes = [
        'check_in',
        'connect_notes',
        'discover_notes',
        'deeper_reflection',
      ];

      for (final type in noteTypes) {
        await journalRepo.saveJournalDraft(
          uid: 'journaluser',
          week: 3,
          day: 4,
          reflection: 'Saved $type',
          type: type,
        );
      }

      for (final type in noteTypes) {
        final journal = await journalRepo.getJournalById(
          'journaluser_week3_day4_$type',
        );
        expect(journal, isNotNull);
        expect(journal!.uid, 'journaluser');
        expect(journal.week, 3);
        expect(journal.day, 4);
        expect(journal.reflection, 'Saved $type');
        expect(journal.type, type);
      }
    });

    test('streams notes without requiring a createdAt field', () async {
      await journalRepo.saveJournalDraft(
        uid: 'journaluser',
        week: 2,
        day: 3,
        reflection: 'Connect note',
        type: 'connect_notes',
        lessonId: 'week02_day03',
      );
      await journalRepo.saveJournalDraft(
        uid: 'journaluser',
        week: 2,
        day: 3,
        reflection: 'Season note',
        type: 'discover_notes',
      );

      final notes = await journalRepo.streamJournals('journaluser').first;

      expect(notes, hasLength(2));
      expect(notes.map((note) => note.type),
          containsAll(['connect_notes', 'discover_notes']));
      final connectNote = await journalRepo
          .getJournalById('journaluser_week2_day3_connect_notes');
      expect(
        (await fakeFirestore.collection('journals').doc(connectNote!.id).get())
            .data()?['lessonId'],
        'week02_day03',
      );
    });

    test('journal drafts use one document across families', () async {
      await journalRepo.saveJournalDraft(
        uid: 'mentor.user',
        week: 3,
        day: 4,
        reflection: 'First family notes',
        type: 'discover_notes',
        familyId: 'family_one',
        familyName: 'Family One',
      );
      await journalRepo.saveJournalDraft(
        uid: 'mentor.user',
        week: 3,
        day: 4,
        reflection: 'Second family notes',
        type: 'discover_notes',
        familyId: 'family_two',
        familyName: 'Family Two',
      );

      final firstFamily = await journalRepo.getJournalById(
        'mentor.user_week3_day4_discover_notes',
      );

      expect(firstFamily?.reflection, 'Second family notes');
      final firstFamilyDocument = await fakeFirestore
          .collection('journals')
          .doc('mentor.user_week3_day4_discover_notes')
          .get();
      expect(firstFamilyDocument.data()?['familyId'], isNull);
      expect(firstFamilyDocument.data()?['familyName'], isNull);

      final byFamilyOne = await journalRepo
          .watchJournalDraft(
            'mentor.user',
            3,
            4,
            'discover_notes',
            familyId: 'family_one',
          )
          .first;
      final byFamilyTwo = await journalRepo
          .watchJournalDraft(
            'mentor.user',
            3,
            4,
            'discover_notes',
            familyId: 'family_two',
          )
          .first;
      expect(byFamilyOne?.reflection, 'Second family notes');
      expect(byFamilyTwo?.reflection, 'Second family notes');
    });

    test('autosave flushes pending text when the stage is closed', () async {
      final autosave = JournalDraftAutosave();
      var savedText = '';

      autosave.schedule(() async {
        savedText = 'latest reflection';
      });

      await autosave.flush();

      expect(savedText, 'latest reflection');
      autosave.dispose();
    });

    test('daily completion reflection is saved for the completed lesson day',
        () async {
      await journalRepo.saveJournalDraft(
        uid: 'journaluser',
        week: 2,
        day: 4,
        reflection: 'Today I learned to trust God.',
        type: 'daily_completion',
      );

      final reflection = await journalRepo.getJournalById(
        'journaluser_week2_day4_daily_completion',
      );

      expect(reflection, isNotNull);
      expect(reflection!.week, 2);
      expect(reflection.day, 4);
      expect(reflection.reflection, 'Today I learned to trust God.');
    });

    test('journal draft key supports usernames containing underscores', () {
      final key = parseJournalDraftKey('journal_user_2_4_daily_completion');

      expect(key, isNotNull);
      expect(key!.uid, 'journal_user');
      expect(key.week, 2);
      expect(key.day, 4);
      expect(key.type, 'daily_completion');
    });

    test('journal draft stream key does not vary by family', () {
      final key = parseJournalDraftKey(
        journalDraftStreamKey(
          uid: 'mentor_user',
          week: 2,
          day: 4,
          type: 'connect_notes',
          familyId: 'family_123',
        ),
      );

      expect(key, isNotNull);
      expect(key!.uid, 'mentor_user');
      expect(key.week, 2);
      expect(key.day, 4);
      expect(key.type, 'connect_notes');
      expect(key.familyId, isNull);

      expect(
        journalDraftStreamKey(
          uid: 'mentor_user',
          week: 2,
          day: 4,
          type: 'connect_notes',
          familyId: 'family_456',
        ),
        'mentor_user|2|4|connect_notes',
      );
      final legacyKey = parseJournalDraftKey(
        journalDraftStreamKey(
          uid: 'mentor_user',
          week: 2,
          day: 4,
          type: 'connect_notes',
          familyId: 'family_123',
          legacyUid: 'old-account-id',
        ),
      );
      expect(legacyKey?.familyId, isNull);
      expect(legacyKey?.legacyUid, 'old-account-id');
    });

    test('journal draft stream key still parses previously stored keys', () {
      final key = parseJournalDraftKey(
        'mentor_user|2|4|connect_notes|family_123',
      );

      expect(key, isNotNull);
      expect(key!.uid, 'mentor_user');
      expect(key.familyId, 'family_123');
    });

    test('journal draft lookup falls back to the previous account ID',
        () async {
      await fakeFirestore
          .collection('journals')
          .doc('old-account-id_family_old-family_week2_day4_discover_notes')
          .set({
        'uid': 'old-account-id',
        'week': 2,
        'day': 4,
        'reflection': 'Notes saved before the username key was introduced',
        'type': 'discover_notes',
        'familyId': 'old-family',
      });

      final previousNotes = await journalRepo
          .watchJournalDraft(
            'disciple.user',
            2,
            4,
            'discover_notes',
            legacyUid: 'old-account-id',
          )
          .first;

      expect(
        previousNotes?.reflection,
        'Notes saved before the username key was introduced',
      );
    });

    test(
        'createJournal, getJournalById, updateJournal, and deleteJournal work successfully',
        () async {
      const uid = 'journaluser';
      const reflection = 'Today I learned about faith.';

      // Create journal entry
      final journalId = await journalRepo.createJournal(
        uid: uid,
        week: 1,
        day: 2,
        reflection: reflection,
      );

      expect(journalId, isNotEmpty);

      // Read journal entry
      final journal = await journalRepo.getJournalById(journalId);
      expect(journal, isNotNull);
      expect(journal!.uid, equals(uid));
      expect(journal.week, equals(1));
      expect(journal.day, equals(2));
      expect(journal.reflection, equals(reflection));
      expect(journal.createdAt, isNotNull);
      expect(journal.updatedAt, isNotNull);

      // Update journal entry
      const newReflection = 'Updated reflection on grace.';
      await journalRepo.updateJournal(id: journalId, reflection: newReflection);

      final updatedJournal = await journalRepo.getJournalById(journalId);
      expect(updatedJournal!.reflection, equals(newReflection));

      // Get user journals list
      final journalsList = await journalRepo.getJournals(uid);
      expect(journalsList.length, equals(1));
      expect(journalsList.first.reflection, equals(newReflection));

      // Delete journal entry
      await journalRepo.deleteJournal(journalId);
      final deletedJournal = await journalRepo.getJournalById(journalId);
      expect(deletedJournal, isNull); // Should be null
    });
  });
}
