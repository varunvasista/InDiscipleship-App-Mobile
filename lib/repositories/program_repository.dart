import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/program_week.dart';

class ProgramRepository {
  final FirebaseFirestore _firestore;
  List<ProgramWeek>? _cachedWeeks;

  ProgramRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _programCollection =>
      _firestore.collection('program');

  /// Fetches all week documents from Firestore, sorted by order.
  /// Caches the results in memory to minimize Firestore reads.
  Future<List<ProgramWeek>> getAllWeeks() async {
    if (_cachedWeeks != null) {
      return _cachedWeeks!;
    }

    try {
      final snapshot = await _programCollection.orderBy('order').get();
      final weeks =
          snapshot.docs.map((doc) => ProgramWeek.fromFirestore(doc)).toList();
      _cachedWeeks = weeks;
      return weeks;
    } catch (e) {
      // Return empty list or rethrow depending on needs, but handling gracefully
      return [];
    }
  }

  /// Gets a specific week by its order field.
  Future<ProgramWeek?> getWeek(int order) async {
    final weeks = await getAllWeeks();
    for (final week in weeks) {
      if (week.order == order) {
        return week;
      }
    }
    return null;
  }

  /// Gets a specific week by its document ID.
  Future<ProgramWeek?> getWeekById(String id) async {
    final weeks = await getAllWeeks();
    for (final week in weeks) {
      if (week.id == id) {
        return week;
      }
    }
    return null;
  }

  /// Clears the in-memory cache.
  void clearCache() {
    _cachedWeeks = null;
  }

  /// Seeding function to create the 12 week documents if they do not already exist.
  /// Does not run during normal app startup, but can be invoked manually or in tests.
  Future<void> seedProgramWeeksIfEmpty() async {
    final titles = [
      "Week 1 – Come to Jesus as You Are",
      "Week 2 – Honor Jesus as Lord",
      "Week 3 – Receive a Fresh Baptism of the Holy Spirit",
      "Week 4 – Discover Jesus in the Word and Prayer",
      "Week 5 – Love Your Family Well",
      "Week 6 – Help Someone Follow Jesus Too!",
      "Week 7 – Live Your Amazing Mission",
      "Week 8 – Know Your Foundation with Jesus",
      "Week 9 – Know the Real Jesus",
      "Week 10 – Trust Jesus",
      "Week 11 – Focus on Jesus Till the End",
      "Week 12 – Commit to Jesus"
    ];

    final batch = _firestore.batch();
    bool needsCommit = false;

    for (int i = 0; i < 12; i++) {
      final docId = 'week${i + 1}';
      final docRef = _programCollection.doc(docId);
      final docSnap = await docRef.get();

      if (!docSnap.exists) {
        batch.set(docRef, {
          'title': titles[i],
          'description': '',
          'order': i + 1,
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        needsCommit = true;
      }
    }

    if (needsCommit) {
      await batch.commit();
      clearCache();
    }
  }
}

final programRepositoryProvider = Provider<ProgramRepository>((ref) {
  return ProgramRepository();
});

final programWeeksProvider = FutureProvider<List<ProgramWeek>>((ref) async {
  final repo = ref.watch(programRepositoryProvider);
  return repo.getAllWeeks();
});
