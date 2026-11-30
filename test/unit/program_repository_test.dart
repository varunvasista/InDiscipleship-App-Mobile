import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:indiscipleship/repositories/program_repository.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late ProgramRepository programRepo;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    programRepo = ProgramRepository(firestore: fakeFirestore);
  });

  group('ProgramRepository Tests', () {
    test('getAllWeeks returns empty list when collection does not exist',
        () async {
      final weeks = await programRepo.getAllWeeks();
      expect(weeks, isEmpty);
    });

    test('seedProgramWeeksIfEmpty creates 12 weeks, sorted correctly',
        () async {
      // Run seed utility
      await programRepo.seedProgramWeeksIfEmpty();

      // Retrieve all weeks
      final weeks = await programRepo.getAllWeeks();
      expect(weeks.length, equals(12));

      // Verify sorting order and details
      for (int i = 0; i < 12; i++) {
        expect(weeks[i].order, equals(i + 1));
        expect(weeks[i].id, equals('week${i + 1}'));
        expect(weeks[i].isActive, isTrue);
      }

      expect(weeks[0].title, equals('Week 1 – Come to Jesus as You Are'));
      expect(weeks[11].title, equals('Week 12 – Commit to Jesus'));
    });

    test('getWeek returns correct week by order', () async {
      await programRepo.seedProgramWeeksIfEmpty();

      final week = await programRepo.getWeek(3);
      expect(week, isNotNull);
      expect(week!.order, equals(3));
      expect(week.title,
          equals('Week 3 – Receive a Fresh Baptism of the Holy Spirit'));
    });

    test('getWeekById returns correct week by document ID', () async {
      await programRepo.seedProgramWeeksIfEmpty();

      final week = await programRepo.getWeekById('week5');
      expect(week, isNotNull);
      expect(week!.id, equals('week5'));
      expect(week.title, equals('Week 5 – Love Your Family Well'));
    });

    test('caching prevents redundant read operations', () async {
      await programRepo.seedProgramWeeksIfEmpty();

      // Load weeks (will populate cache)
      final weeks1 = await programRepo.getAllWeeks();
      expect(weeks1.length, equals(12));

      // Modify a document directly in Firestore to bypass cache
      await fakeFirestore.collection('program').doc('week1').update({
        'title': 'Bypassed Title',
      });

      // Fetch again (should load from cache, seeing the old title)
      final weeks2 = await programRepo.getAllWeeks();
      expect(weeks2.first.title, equals('Week 1 – Come to Jesus as You Are'));

      // Clear cache and fetch (should see new title from Firestore)
      programRepo.clearCache();
      final weeks3 = await programRepo.getAllWeeks();
      expect(weeks3.first.title, equals('Bypassed Title'));
    });
  });
}
