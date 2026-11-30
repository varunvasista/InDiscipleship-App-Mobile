import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/features/mentor/domain/models/mentor_details_model.dart';

void main() {
  late FakeFirebaseFirestore firestore;

  setUp(() {
    firestore = FakeFirebaseFirestore();
  });

  test(
      'keeps an existing mentor profile available when legacy flags are absent',
      () async {
    final mentorRef = firestore.collection('users').doc('mentor1');
    await mentorRef.set({
      'role': 'mentor',
      'isActive': true,
      'fullName': 'Mentor One',
      'mentorProfile': {
        'title': 'Mentor',
        'languages': ['English'],
      },
    });

    final snapshot = await mentorRef.get();
    final mentor = MentorDetailsModel.fromFirestore(snapshot);

    expect(mentor.mentorAvailable, isTrue);
    expect(mentor.mentorProfileCompleted, isTrue);
    expect(mentor.isActive, isTrue);
  });

  test('respects an explicit unavailable status', () async {
    final mentorRef = firestore.collection('users').doc('mentor2');
    await mentorRef.set({
      'role': 'mentor',
      'isActive': true,
      'mentorAvailable': false,
      'mentorProfileCompleted': true,
    });

    final mentor = MentorDetailsModel.fromFirestore(await mentorRef.get());

    expect(mentor.mentorAvailable, isFalse);
  });
}
