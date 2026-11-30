import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/journal_model.dart';

class JournalDraftKey {
  final String uid;
  final int week;
  final int day;
  final String type;
  final String? familyId;
  final String? legacyUid;

  const JournalDraftKey({
    required this.uid,
    required this.week,
    required this.day,
    required this.type,
    this.familyId,
    this.legacyUid,
  });
}

JournalDraftKey? parseJournalDraftKey(String compositeKey) {
  if (compositeKey.contains('|')) {
    final parts = compositeKey.split('|');
    if (parts.length != 4 && parts.length != 5) return null;
    final week = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (week == null || day == null) return null;
    final fifthPart = parts.length == 5 ? parts[4] : null;
    final legacyUid = fifthPart != null && fifthPart.startsWith('legacy:')
        ? fifthPart.substring('legacy:'.length)
        : null;
    return JournalDraftKey(
      uid: parts[0],
      week: week,
      day: day,
      type: parts[3],
      familyId: fifthPart != null && legacyUid == null ? fifthPart : null,
      legacyUid: legacyUid,
    );
  }

  final match = RegExp(r'^(.*)_(\d+)_(\d+)_(.+)$').firstMatch(compositeKey);
  if (match == null) return null;

  return JournalDraftKey(
    uid: match.group(1)!,
    week: int.parse(match.group(2)!),
    day: int.parse(match.group(3)!),
    type: match.group(4)!,
  );
}

String journalDraftStreamKey({
  required String uid,
  required int week,
  required int day,
  required String type,
  String? familyId,
  String? legacyUid,
}) =>
    legacyUid == null || legacyUid == uid
        ? '$uid|$week|$day|$type'
        : '$uid|$week|$day|$type|legacy:$legacyUid';

String? journalFamilyId({
  required String? teachingFamilyId,
  required String? discipleFamilyId,
}) {
  final familyId = teachingFamilyId?.trim().isNotEmpty == true
      ? teachingFamilyId
      : discipleFamilyId;
  return familyId?.trim().isNotEmpty == true ? familyId : null;
}

bool journalRequiresFamilyScope(
    {required bool isTeaching,
    required bool isMentorControlled,
    required String? journeyType,
    r}) {
  // Journal drafts belong to the user, not their current family.
  return false;
}

String? journalOwnerUid({
  required String progressUid,
  required bool isTeaching,
  required String? currentUsername,
}) {
  final username = currentUsername?.trim().toLowerCase();
  if (username != null && username.isNotEmpty) return username;
  return isTeaching ? null : progressUid;
}

class JournalDraftAutosave {
  Timer? _timer;
  Future<void> Function()? _pendingWrite;
  bool _isWriting = false;

  bool get hasPendingWrite => _pendingWrite != null || _isWriting;

  void schedule(Future<void> Function() write) {
    _timer?.cancel();
    _pendingWrite = write;
    _timer = Timer(const Duration(seconds: 1), () {
      unawaited(flush());
    });
  }

  Future<void> flush() async {
    _timer?.cancel();
    _timer = null;
    final write = _pendingWrite;
    _pendingWrite = null;
    if (write != null) {
      _isWriting = true;
      await _write(write);
    }
  }

  void dispose() {
    unawaited(flush());
  }

  Future<void> _write(Future<void> Function() write) async {
    try {
      await write();
    } catch (error, stackTrace) {
      developer.log(
        'Failed to save journal draft',
        name: 'JournalDraftAutosave',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _isWriting = false;
    }
  }
}

class JournalRepository {
  final FirebaseFirestore _firestore;

  JournalRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _journalsCollection =>
      _firestore.collection('journals');

  /// Creates a new journal entry.
  Future<String> createJournal({
    required String uid,
    required int week,
    required int day,
    required String reflection,
    String type = 'general',
  }) async {
    final docId = '${uid}_week${week}_day${day}_$type';
    final docRef = _journalsCollection.doc(docId);
    final journal = JournalModel(
      id: docRef.id,
      uid: uid,
      week: week,
      day: day,
      reflection: reflection,
      type: type,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // Save using standard Map conversion with server timestamp helper
    await docRef.set({
      'uid': journal.uid,
      'week': journal.week,
      'day': journal.day,
      'reflection': journal.reflection,
      'type': journal.type,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }

  /// Gets a journal entry by document ID.
  Future<JournalModel?> getJournalById(String id) async {
    final doc = await _journalsCollection.doc(id).get();
    if (doc.exists) {
      return JournalModel.fromFirestore(doc);
    }
    return null;
  }

  /// Gets journal entries for a user sorted by createdAt descending.
  Future<List<JournalModel>> getJournals(String uid) async {
    final snapshot = await _journalsCollection
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => JournalModel.fromFirestore(doc)).toList();
  }

  /// Streams journal entries for a user.
  Stream<List<JournalModel>> streamJournals(String uid) {
    return _journalsCollection.where('uid', isEqualTo: uid).snapshots().map(
        (snapshot) =>
            snapshot.docs.map((doc) => JournalModel.fromFirestore(doc)).toList()
              ..sort((first, second) {
                final weekOrder = second.week.compareTo(first.week);
                if (weekOrder != 0) return weekOrder;
                final dayOrder = second.day.compareTo(first.day);
                if (dayOrder != 0) return dayOrder;
                final firstUpdated =
                    first.updatedAt ?? first.createdAt ?? DateTime(1970);
                final secondUpdated =
                    second.updatedAt ?? second.createdAt ?? DateTime(1970);
                return secondUpdated.compareTo(firstUpdated);
              }));
  }

  /// Updates a journal entry.
  Future<void> updateJournal({
    required String id,
    required String reflection,
  }) async {
    await _journalsCollection.doc(id).update({
      'reflection': reflection,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Deletes a journal entry.
  Future<void> deleteJournal(String id) async {
    await _journalsCollection.doc(id).delete();
  }

  /// Upserts a journal entry (creates if it doesn't exist, updates if it does).
  Future<void> saveJournalDraft({
    required String uid,
    required int week,
    required int day,
    required String reflection,
    String type = 'general',
    String? lessonId,
    String? familyId,
    String? familyName,
  }) async {
    final docId = '${uid}_week${week}_day${day}_$type';
    await _journalsCollection.doc(docId).set({
      'uid': uid,
      'week': week,
      'day': day,
      'reflection': reflection,
      'type': type,
      if (lessonId != null && lessonId.isNotEmpty) 'lessonId': lessonId,
      'updatedAt': FieldValue.serverTimestamp(),
      // We don't overwrite createdAt if it exists, so we only set updatedAt.
      // Firestore merge will keep createdAt intact if the document exists.
    }, SetOptions(merge: true));
  }

  /// Watches a single journal entry based on composite key.
  Stream<JournalModel?> watchJournalDraft(
    String uid,
    int week,
    int day,
    String type, {
    String? familyId,
    String? legacyUid,
  }) {
    final docId = '${uid}_week${week}_day${day}_$type';
    return _journalsCollection.doc(docId).snapshots().asyncMap((doc) async {
      if (doc.exists) {
        return JournalModel.fromFirestore(doc);
      }
      if (legacyUid != null && legacyUid != uid) {
        final legacyJournals =
            await _journalsCollection.where('uid', isEqualTo: legacyUid).get();
        final matchingJournals = legacyJournals.docs.where((legacyDoc) {
          final data = legacyDoc.data();
          return data['week'] == week &&
              data['day'] == day &&
              data['type'] == type;
        }).toList()
          ..sort((first, second) {
            final firstUpdatedAt = first.data()['updatedAt'] as Timestamp?;
            final secondUpdatedAt = second.data()['updatedAt'] as Timestamp?;
            return (secondUpdatedAt?.millisecondsSinceEpoch ?? 0)
                .compareTo(firstUpdatedAt?.millisecondsSinceEpoch ?? 0);
          });
        if (matchingJournals.isNotEmpty) {
          return JournalModel.fromFirestore(matchingJournals.first);
        }
      }
      return null;
    });
  }
}

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  return JournalRepository();
});

final userJournalsStreamProvider =
    StreamProvider.family<List<JournalModel>, String>((ref, uid) {
  final repo = ref.watch(journalRepositoryProvider);
  return repo.streamJournals(uid);
});

final journalDraftStreamProvider =
    StreamProvider.family<JournalModel?, String>((ref, compositeKey) {
  final key = parseJournalDraftKey(compositeKey);
  if (key == null) return Stream.value(null);

  final repo = ref.watch(journalRepositoryProvider);
  return repo.watchJournalDraft(
    key.uid,
    key.week,
    key.day,
    key.type,
    legacyUid: key.legacyUid,
  );
});
