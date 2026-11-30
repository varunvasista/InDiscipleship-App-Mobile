// import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:indiscipleship/models/lesson_model.dart';

// void main() {
//   test('reads verse of the day from Firestore rich text array', () async {
//     final firestore = FakeFirebaseFirestore();
//     final document = await firestore.collection('lessons').add({
//       'week': 1,
//       'day': 2,
//       'verseOfTheDay': [
//         {'insert': 'John 3:16 — For God so loved the world.\n'},
//       ],
//     });

//     final lesson = LessonModel.fromFirestore(await document.get());

//     expect(lesson.verseOfTheDay, 'John 3:16 — For God so loved the world.\n');
//   });

//   test('reads verse of the day from a JSON-encoded rich text array', () async {
//     final firestore = FakeFirebaseFirestore();
//     final document = await firestore.collection('lessons').add({
//       'week': 1,
//       'day': 2,
//       'verseOfTheDay': [
//         '[{"insert":"John 3:16 — For God so loved the world.\\n"}]',
//       ],
//     });

//     final lesson = LessonModel.fromFirestore(await document.get());

//     expect(lesson.verseOfTheDay, 'John 3:16 — For God so loved the world.\n');
//   });
// }
