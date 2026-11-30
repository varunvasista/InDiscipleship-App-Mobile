import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/main.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import 'package:indiscipleship/features/user_progress/data/repositories/user_progress_repository.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Graduation Flow Integration Test (Complete)',
      (WidgetTester tester) async {
    final fakeFirestore = FakeFirebaseFirestore();
    const testUid = 'user123';

    // Seed Data
    await fakeFirestore.collection('users').doc(testUid).set({
      'username': testUid,
      'role': 'disciple',
      'journeyType': 'without_mentor',
      'hasCompletedJourney': false,
    });

    await fakeFirestore.collection('user_progress').doc(testUid).set({
      'uid': testUid,
      'journeyType': 'without_mentor',
      'currentWeek': 12,
      'currentDay': 5,
      'currentLessonId': 'week12_day05',
      'completedLessons': 59,
      'completedWeeks': 11,
      'completionPercentage': 59.0 / 60.0,
      'programCompleted': false,
      'dayStreak': 5,
      'totalMinutesSpent': 300,
    });

    await fakeFirestore.collection('lessons').doc('week12_day05').set({
      'id': 'week12_day05',
      'week': 12,
      'day': 5,
      'title': 'Final Lesson',
      'titleKey': 'finalLesson',
      'dayKey': 'day5',
      'descriptionKey': 'desc',
      'categoryKey': 'cat',
      'stage': 'foundation',
      'bibleVerse': 'John 3:16',
      'isLocked': false,
      'challenge': [],
      'stillThirsty': [],
    });

    SharedPreferences.setMockInitialValues({
      'is_logged_in': true,
      'current_username': testUid,
    });

    final sharedPrefs = await SharedPreferences.getInstance();

    final overrides = [
      sharedPreferencesProvider.overrideWithValue(sharedPrefs),
      userProgressRepositoryProvider.overrideWithValue(
          UserProgressRepositoryImpl(firestore: fakeFirestore)),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: const MyApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Test will perform graduation via markLessonComplete natively
    final repo = UserProgressRepositoryImpl(firestore: fakeFirestore);
    final result = await repo.markLessonComplete(
        uid: testUid, week: 12, day: 5, lessonId: 'week12_day05', timeSpent: 5);

    expect(result.lessonCompleted, true);
    expect(result.justGraduated, true);

    // Verify Users document updates
    final userDoc = await fakeFirestore.collection('users').doc(testUid).get();
    final progressDoc =
        await fakeFirestore.collection('user_progress').doc(testUid).get();

    final userData = userDoc.data()!;
    final progressData = progressDoc.data()!;

    expect(userData['role'], 'mentor');
    expect(userData['userType'], 'mentor');
    expect(userData['hasCompletedJourney'], true);

    expect(progressData['programCompleted'], true);
    expect(progressData['completionPercentage'], 1.0); // 60/60
    expect(progressData['completedLessons'], 60);
    expect(progressData['completedWeeks'], 12);
  });
}
