import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:indiscipleship/features/mentor/domain/models/elijah_family_model.dart';
import 'package:indiscipleship/features/profile/data/models/user_profile_model.dart';
import 'package:indiscipleship/features/mentor/domain/models/family_active_lesson_model.dart';
import 'package:indiscipleship/features/mentor/domain/models/start_lesson_result.dart';
import 'package:indiscipleship/models/user_progress.dart';

class FamilyChangeResult {
  final String discipleId;
  final String? oldFamilyId;
  final String? oldFamilyName;
  final String? newFamilyId;
  final String? newFamilyName;

  FamilyChangeResult({
    required this.discipleId,
    this.oldFamilyId,
    this.oldFamilyName,
    this.newFamilyId,
    this.newFamilyName,
  });
}

class ElijahFamilyRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  ElijahFamilyRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String _normalizeMentorId(String mentorId) => mentorId.trim().toLowerCase();

  Stream<List<ElijahFamilyModel>> watchFamilies(String mentorId) {
    return _firestore
        .collection('elijah_families')
        .where('mentorId', isEqualTo: mentorId)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ElijahFamilyModel.fromFirestore(doc))
          .toList()
        ..sort((a, b) {
          final aDate = a.lastActivityAt ?? a.updatedAt;
          final bDate = b.lastActivityAt ?? b.updatedAt;
          final dateCompare = bDate.compareTo(aDate);
          if (dateCompare != 0) return dateCompare;
          return a.familyName.compareTo(b.familyName);
        });
    });
  }

  Stream<List<UserProfileModel>> watchFamilyMembers(String familyId) {
    return _firestore
        .collection('users')
        .where('elijahFamilyId', isEqualTo: familyId)
        .where('role', isEqualTo: 'disciple')
        .snapshots()
        .asyncMap((snapshot) async {
      final list = <UserProfileModel>[];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        data['uid'] = doc.id; // ensure uid is set
        try {
          final progDoc =
              await _firestore.collection('user_progress').doc(doc.id).get();
          if (progDoc.exists) {
            final progData = progDoc.data();
            if (progData != null) {
              if (progData.containsKey('currentWeek')) {
                data['currentWeek'] = progData['currentWeek'];
              }
              if (progData.containsKey('currentDay')) {
                data['currentDay'] = progData['currentDay'];
              }
              if (progData.containsKey('completedWeeks')) {
                data['completedWeeks'] = progData['completedWeeks'];
              }
            }
          }
        } catch (_) {}
        list.add(UserProfileModel.fromFirestore(data));
      }
      return list;
    });
  }

  Stream<List<UserProfileModel>> watchAllElishaPeople(String mentorId) {
    return _firestore
        .collection('users')
        .where('mentorId', isEqualTo: mentorId)
        .where('mentorConnected', isEqualTo: true)
        .where('role', isEqualTo: 'disciple')
        .snapshots()
        .asyncMap((snapshot) async {
      final list = <UserProfileModel>[];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        data['uid'] = doc.id; // ensure uid is set
        try {
          final progDoc =
              await _firestore.collection('user_progress').doc(doc.id).get();
          if (progDoc.exists) {
            final progData = progDoc.data();
            if (progData != null) {
              if (progData.containsKey('currentWeek')) {
                data['currentWeek'] = progData['currentWeek'];
              }
              if (progData.containsKey('currentDay')) {
                data['currentDay'] = progData['currentDay'];
              }
              if (progData.containsKey('completedWeeks')) {
                data['completedWeeks'] = progData['completedWeeks'];
              }
            }
          }
        } catch (_) {}
        list.add(UserProfileModel.fromFirestore(data));
      }
      return list;
    });
  }

  Future<void> _logAudit(String action, String details,
      {String? targetId}) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _firestore.collection('audit_logs').add({
      'action': action,
      'details': details,
      'targetId': targetId,
      'userId': user.uid,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<String> createFamily({
    required String mentorId,
    required String familyName,
    String? description,
    int? maxMembers,
  }) async {
    final normalizedMentorId = _normalizeMentorId(mentorId);
    if (normalizedMentorId.isEmpty) {
      throw ArgumentError.value(mentorId, 'mentorId', 'Must not be empty.');
    }

    final trimmedName = familyName.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (trimmedName.length < 3 || trimmedName.length > 50) {
      throw Exception("Family name must be between 3 and 50 characters.");
    }

    final existingSnap = await _firestore
        .collection('elijah_families')
        .where('mentorId', isEqualTo: normalizedMentorId)
        .where('isActive', isEqualTo: true)
        .get();

    final normalizedNewName = trimmedName.toLowerCase();
    for (var doc in existingSnap.docs) {
      final existingName = (doc.data()['familyName'] as String? ?? '')
          .trim()
          .replaceAll(RegExp(r'\s+'), ' ');
      if (existingName.toLowerCase() == normalizedNewName) {
        throw Exception("An Elijah Family with this name already exists.");
      }
    }

    final now = DateTime.now();
    final newFamily = ElijahFamilyModel(
      id: '', // Generated by firestore
      mentorId: normalizedMentorId,
      familyName: trimmedName,
      description: description,
      memberCount: 0,
      maxMembers: maxMembers ?? 6,
      createdAt: now,
      updatedAt: now,
      isActive: true,
      lastActivityAt: now,
      createdBy: normalizedMentorId,
    );

    final docRef =
        await _firestore.collection('elijah_families').add(newFamily.toMap());
    final familyId = docRef.id;

    // Create Chat Document
    final chatDocRef = _firestore.collection('family_chats').doc(familyId);
    await chatDocRef.set({
      'familyId': familyId,
      'familyName': trimmedName,
      'mentorId': normalizedMentorId,
      'mentorName': _auth.currentUser?.displayName ?? '',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'memberCount': 0,
      'isActive': true,
    });

    // Add Mentor Participant
    await chatDocRef.collection('participants').doc(normalizedMentorId).set({
      'userId': normalizedMentorId,
      'role': 'mentor',
      'joinedAt': FieldValue.serverTimestamp(),
      'isMuted': false,
      'isPinned': false,
    });

    await _logAudit('CREATE_FAMILY', 'Created family $trimmedName',
        targetId: familyId);
    return familyId;
  }

  Future<void> renameFamily(
      String familyId, String newName, String mentorId) async {
    final trimmedName = newName.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (trimmedName.length < 3 || trimmedName.length > 50) {
      throw Exception("Family name must be between 3 and 50 characters.");
    }

    final existingSnap = await _firestore
        .collection('elijah_families')
        .where('mentorId', isEqualTo: mentorId)
        .where('isActive', isEqualTo: true)
        .get();

    final normalizedNewName = trimmedName.toLowerCase();
    for (var doc in existingSnap.docs) {
      if (doc.id == familyId) continue; // Skip checking against itself
      final existingName = (doc.data()['familyName'] as String? ?? '')
          .trim()
          .replaceAll(RegExp(r'\s+'), ' ');
      if (existingName.toLowerCase() == normalizedNewName) {
        throw Exception("An Elijah Family with this name already exists.");
      }
    }

    await _firestore.collection('elijah_families').doc(familyId).update({
      'familyName': trimmedName,
      'updatedAt': FieldValue.serverTimestamp(),
      'lastActivityAt': FieldValue.serverTimestamp(),
    });

    await _firestore.collection('family_chats').doc(familyId).update({
      'familyName': trimmedName,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    final messageRef = _firestore
        .collection('family_chats')
        .doc(familyId)
        .collection('messages')
        .doc();
    final systemText = 'Mentor renamed the family to $trimmedName.';
    await messageRef.set({
      'messageId': messageRef.id,
      'senderId': 'system',
      'senderName': 'System',
      'senderRole': 'system',
      'message': systemText,
      'messageType': 'system',
      'createdAt': FieldValue.serverTimestamp(),
      'deleted': false,
      'isAnnouncement': false,
      'pinned': false,
    });

    await _firestore.collection('family_chats').doc(familyId).update({
      'lastMessage': systemText,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastMessageBy': 'system',
    });

    await _logAudit('RENAME_FAMILY', 'Renamed family to $trimmedName',
        targetId: familyId);
  }

  Future<void> updateFamily(
    String familyId, {
    String? description,
    int? maxMembers,
  }) async {
    final updates = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
      'lastActivityAt': FieldValue.serverTimestamp(),
    };
    if (description != null) updates['description'] = description;
    updates['maxMembers'] = maxMembers;

    await _firestore
        .collection('elijah_families')
        .doc(familyId)
        .update(updates);
    await _logAudit('UPDATE_FAMILY', 'Updated family details',
        targetId: familyId);
  }

  Future<void> deleteFamily(String familyId) async {
    final docSnap =
        await _firestore.collection('elijah_families').doc(familyId).get();
    if (!docSnap.exists) throw Exception("Family not found");

    final family = ElijahFamilyModel.fromFirestore(docSnap);
    if (family.memberCount > 0) {
      throw Exception(
          "This Elijah Family still contains disciples. Please move or remove all members before deleting this family.");
    }

    await _firestore.collection('elijah_families').doc(familyId).update({
      'isActive': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _logAudit('DELETE_FAMILY', 'Deleted family ${family.familyName}',
        targetId: familyId);
  }

  Future<FamilyChangeResult> assignDiscipleToFamily(
      String discipleId, String familyId) async {
    String familyName = "";
    String? oldFamilyId;
    String? oldFamilyName;

    await _firestore.runTransaction((transaction) async {
      final familyRef = _firestore.collection('elijah_families').doc(familyId);
      final discipleRef = _firestore.collection('users').doc(discipleId);

      final familySnap = await transaction.get(familyRef);
      if (!familySnap.exists) {
        throw Exception("Elijah Family not found.");
      }
      final family = ElijahFamilyModel.fromFirestore(familySnap);
      familyName = family.familyName;
      final maxMembers = family.maxMembers;

      final actualCount = family.memberCount;

      if (actualCount >= maxMembers) {
        throw Exception(
            "This Elijah Family has reached its maximum capacity. Please choose another family or create a new one.");
      }

      final discipleSnap = await transaction.get(discipleRef);
      if (!discipleSnap.exists) throw Exception("Disciple not found");

      final currentFamilyId = discipleSnap.data()?['elijahFamilyId'] as String?;
      if (currentFamilyId == familyId) {
        throw Exception(
            "This disciple is already assigned to this Elijah Family.");
      }

      // Remove from current family if they have one
      if (currentFamilyId != null && currentFamilyId.isNotEmpty) {
        oldFamilyId = currentFamilyId;
        final currentFamilyRef =
            _firestore.collection('elijah_families').doc(currentFamilyId);
        final oldFamilySnap = await transaction.get(currentFamilyRef);
        if (oldFamilySnap.exists) {
          final oldFamily = ElijahFamilyModel.fromFirestore(oldFamilySnap);
          if (_normalizeMentorId(oldFamily.mentorId) !=
              _normalizeMentorId(family.mentorId)) {
            throw StateError(
              'This disciple belongs to a family managed by another mentor. '
              'That mentor must remove the disciple before reassignment.',
            );
          }
          oldFamilyName = oldFamily.familyName;

          final oldActualCount = oldFamily.memberCount;

          transaction.update(currentFamilyRef, {
            'memberCount': (oldActualCount - 1).clamp(0, 9999),
            'lastActivityAt': FieldValue.serverTimestamp(),
          });

          final oldChatRef =
              _firestore.collection('family_chats').doc(currentFamilyId);
          transaction.update(oldChatRef, {
            'memberCount': (oldActualCount - 1).clamp(0, 9999),
            'updatedAt': FieldValue.serverTimestamp(),
          });
          transaction
              .delete(oldChatRef.collection('participants').doc(discipleId));

          final oldMessageRef = oldChatRef.collection('messages').doc();
          final discipleName = discipleSnap.data()?['firstName'] ?? 'A member';
          final oldSystemText = '$discipleName was moved to another family.';
          transaction.set(oldMessageRef, {
            'messageId': oldMessageRef.id,
            'senderId': 'system',
            'senderName': 'System',
            'senderRole': 'system',
            'message': oldSystemText,
            'messageType': 'system',
            'createdAt': FieldValue.serverTimestamp(),
            'deleted': false,
            'isAnnouncement': false,
            'pinned': false,
          });
          transaction.update(oldChatRef, {
            'lastMessage': oldSystemText,
            'lastMessageAt': FieldValue.serverTimestamp(),
            'lastMessageBy': 'system',
          });
        }
      }

      // Add to new family
      transaction.update(familyRef, {
        'memberCount': actualCount + 1,
        'lastActivityAt': FieldValue.serverTimestamp(),
      });

      final newChatRef = _firestore.collection('family_chats').doc(familyId);
      transaction.update(newChatRef, {
        'memberCount': actualCount + 1,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(newChatRef.collection('participants').doc(discipleId), {
        'userId': discipleId,
        'role': 'disciple',
        'joinedAt': FieldValue.serverTimestamp(),
        'isMuted': false,
        'isPinned': false,
      });

      final newMessageRef = newChatRef.collection('messages').doc();
      final discipleName = discipleSnap.data()?['firstName'] ?? 'A member';
      final newSystemText = '$discipleName joined the family.';
      transaction.set(newMessageRef, {
        'messageId': newMessageRef.id,
        'senderId': 'system',
        'senderName': 'System',
        'senderRole': 'system',
        'message': newSystemText,
        'messageType': 'system',
        'createdAt': FieldValue.serverTimestamp(),
        'deleted': false,
        'isAnnouncement': false,
        'pinned': false,
      });
      transaction.update(newChatRef, {
        'lastMessage': newSystemText,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'lastMessageBy': 'system',
      });

      // Update disciple
      transaction.update(discipleRef, {
        'elijahFamilyId': familyId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });

    final isMove = oldFamilyId != null && oldFamilyId!.isNotEmpty;
    await _logAudit(
      isMove ? 'MOVE_DISCIPLE' : 'ASSIGN_DISCIPLE',
      '${isMove ? "Moved" : "Assigned"} disciple $discipleId to family $familyName',
      targetId: discipleId,
    );

    return FamilyChangeResult(
      discipleId: discipleId,
      oldFamilyId: oldFamilyId,
      oldFamilyName: oldFamilyName,
      newFamilyId: familyId,
      newFamilyName: familyName,
    );
  }

  Future<FamilyChangeResult> removeDiscipleFromFamily(
      String discipleId, String familyId) async {
    String familyName = '';

    await _firestore.runTransaction((transaction) async {
      final familyRef = _firestore.collection('elijah_families').doc(familyId);
      final discipleRef = _firestore.collection('users').doc(discipleId);
      final chatRef = _firestore.collection('family_chats').doc(familyId);
      final progressRef =
          _firestore.collection('user_progress').doc(discipleId);

      final familySnap = await transaction.get(familyRef);
      final discipleSnap = await transaction.get(discipleRef);
      final chatSnap = await transaction.get(chatRef);
      final progressSnap = await transaction.get(progressRef);

      if (!familySnap.exists) {
        throw StateError('Elijah Family not found.');
      }
      if (!discipleSnap.exists) {
        throw StateError('Disciple not found.');
      }
      if (discipleSnap.data()?['elijahFamilyId'] != familyId) {
        throw StateError('Disciple is not assigned to this Elijah Family.');
      }

      final family = ElijahFamilyModel.fromFirestore(familySnap);
      familyName = family.familyName;
      final discipleData = discipleSnap.data()!;
      final mentorId = discipleData['mentorId'] as String?;
      final inviteRef = mentorId == null || mentorId.isEmpty
          ? null
          : _firestore
              .collection('mentor_invites')
              .doc('${discipleId}_$mentorId');
      final inviteSnap =
          inviteRef == null ? null : await transaction.get(inviteRef);
      final currentLessonId =
          progressSnap.data()?['currentLessonId'] as String?;
      final lessonProgressRef =
          currentLessonId == null || currentLessonId.isEmpty
              ? null
              : progressRef.collection('lesson_progress').doc(currentLessonId);
      final lessonProgressSnap = lessonProgressRef == null
          ? null
          : await transaction.get(lessonProgressRef);

      transaction.update(familyRef, {
        'memberCount': (family.memberCount - 1).clamp(0, 9999),
        'lastActivityAt': FieldValue.serverTimestamp(),
      });

      if (chatSnap.exists) {
        final currentMemberCount = chatSnap.data()?['memberCount'] as int? ?? 1;
        transaction.update(chatRef, {
          'memberCount': (currentMemberCount - 1).clamp(0, 9999),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      transaction.delete(chatRef.collection('participants').doc(discipleId));

      transaction.update(discipleRef, {
        'elijahFamilyId': FieldValue.delete(),
        'mentorConnected': false,
        'mentorId': FieldValue.delete(),
        'mentorName': FieldValue.delete(),
        'mentorRequestStatus': FieldValue.delete(),
        'mentorConnectedAt': FieldValue.delete(),
        'mentorAcceptanceSeen': true,
        'journeyType': 'without_mentor',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (progressSnap.exists) {
        transaction.set(
          progressRef,
          {
            'journeyType': 'without_mentor',
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }
      if (lessonProgressRef != null &&
          lessonProgressSnap?.exists == true &&
          lessonProgressSnap?.data()?['completed'] != true) {
        final lessonData = lessonProgressSnap!.data()!;
        final rawStages = lessonData['stages'] as Map? ?? const {};
        final stages = Map<String, dynamic>.from(rawStages);
        const stagesWithoutMentor = [
          ['checkIn', 'check_in'],
          ['connect'],
          ['discover'],
          ['challenge'],
          ['stillThirsty', 'still_thirsty'],
        ];
        bool isStageComplete(List<String> names) =>
            names.any((name) => stages[name] == true);

        final completedStages =
            stagesWithoutMentor.where(isStageComplete).length;
        var currentStage = 'stillThirsty';
        for (final stageNames in stagesWithoutMentor) {
          if (!isStageComplete(stageNames)) {
            currentStage = stageNames.first;
            break;
          }
        }

        transaction.set(
          lessonProgressRef,
          {
            'currentStage': currentStage,
            'completedStages': completedStages,
            'totalStages': stagesWithoutMentor.length,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }
      if (inviteRef != null &&
          inviteSnap?.exists == true &&
          inviteSnap?.data()?['status'] == 'accepted') {
        transaction.update(inviteRef, {
          'status': 'cancelled',
          'updatedAt': FieldValue.serverTimestamp(),
          'cancelledAt': FieldValue.serverTimestamp(),
        });
      }
    });

    await _logAudit(
      'REMOVE_DISCIPLE',
      'Removed disciple $discipleId from family $familyName',
      targetId: discipleId,
    );

    return FamilyChangeResult(
      discipleId: discipleId,
      oldFamilyId: familyId,
      oldFamilyName: familyName,
      newFamilyId: null,
      newFamilyName: null,
    );
  }

  Future<List<ElijahFamilyModel>> getMentorFamilies(String mentorId) async {
    final snapshot = await _firestore
        .collection('elijah_families')
        .where('mentorId', isEqualTo: mentorId)
        .where('isActive', isEqualTo: true)
        .get();

    final families = snapshot.docs
        .map((doc) => ElijahFamilyModel.fromFirestore(doc))
        .toList();

    families.sort((a, b) {
      final aDate = a.lastActivityAt ?? a.updatedAt;
      final bDate = b.lastActivityAt ?? b.updatedAt;
      final dateCompare = bDate.compareTo(aDate);
      if (dateCompare != 0) return dateCompare;
      return a.familyName.compareTo(b.familyName);
    });

    return families;
  }

  Future<StartLessonResult> startLessonForFamily({
    required String mentorId,
    required String familyId,
  }) async {
    try {
      final familyActiveRef =
          _firestore.collection('family_active_lessons').doc(familyId);
      final initialCheck = await familyActiveRef.get();
      if (initialCheck.exists) {
        final activeLesson =
            FamilyActiveLessonModel.fromMap(initialCheck.data()!);
        debugPrint(
            'Repository startLessonForFamily existing: familyId=$familyId, lessonId=${activeLesson.lessonId}, week=${activeLesson.week}, day=${activeLesson.day}');
        final programCompleted = activeLesson.programCompleted ||
            (activeLesson.week == 12 &&
                activeLesson.day == 5 &&
                await _isFinalFamilyLessonCompleted(familyId));
        if (programCompleted) {
          if (!activeLesson.programCompleted) {
            await familyActiveRef.set(
              {'programCompleted': true},
              SetOptions(merge: true),
            );
          }
          return StartLessonResult(
            status: StartLessonStatus.completed,
            familyId: familyId,
            lessonId: activeLesson.lessonId,
            week: activeLesson.week,
            day: activeLesson.day,
          );
        }
        return StartLessonResult(
          status: StartLessonStatus.alreadyStarted,
          familyId: familyId,
          lessonId: activeLesson.lessonId,
          week: activeLesson.week,
          day: activeLesson.day,
        );
      }

      if (await _isFinalFamilyLessonCompleted(familyId)) {
        final completedLesson = FamilyActiveLessonModel(
          familyId: familyId,
          mentorId: mentorId,
          lastStartedBy: mentorId,
          lessonId: 'week12_day05',
          week: 12,
          day: 5,
          startedAt: DateTime.now(),
          updatedAt: DateTime.now(),
          programCompleted: true,
        );
        await familyActiveRef.set(completedLesson.toMap());
        return StartLessonResult(
          status: StartLessonStatus.completed,
          familyId: familyId,
          lessonId: completedLesson.lessonId,
          week: completedLesson.week,
          day: completedLesson.day,
        );
      }

      // Find at least one active disciple in this family to initialize the family's progress
      final disciplesSnap = await _firestore
          .collection('users')
          .where('elijahFamilyId', isEqualTo: familyId)
          .where('role', isEqualTo: 'disciple')
          .where('mentorConnected', isEqualTo: true)
          .limit(1)
          .get();

      if (disciplesSnap.docs.isEmpty) {
        return StartLessonResult(
          status: StartLessonStatus.error,
          familyId: familyId,
          lessonId: '',
          week: 1,
          day: 1,
          errorMessage: 'No active disciples found in this family.',
        );
      }

      final discipleId = disciplesSnap.docs.first.id;
      final progressDoc =
          await _firestore.collection('user_progress').doc(discipleId).get();

      if (!progressDoc.exists) {
        return StartLessonResult(
          status: StartLessonStatus.error,
          familyId: familyId,
          lessonId: '',
          week: 1,
          day: 1,
          errorMessage: 'Disciple progress not found.',
        );
      }

      final familyProgress = UserProgress.fromFirestore(progressDoc);

      StartLessonResult? transactionResult;

      await _firestore.runTransaction((transaction) async {
        try {
          final familyActiveSnap = await transaction.get(familyActiveRef);

          if (familyActiveSnap.exists) {
            final activeLesson =
                FamilyActiveLessonModel.fromMap(familyActiveSnap.data()!);
            transactionResult = StartLessonResult(
              status: activeLesson.programCompleted
                  ? StartLessonStatus.completed
                  : StartLessonStatus.alreadyStarted,
              familyId: familyId,
              lessonId: activeLesson.lessonId,
              week: activeLesson.week,
              day: activeLesson.day,
            );
            return;
          }

          final newActiveLesson = FamilyActiveLessonModel(
            familyId: familyId,
            mentorId: mentorId,
            lastStartedBy: mentorId,
            lessonId: familyProgress.currentLessonId,
            week: familyProgress.currentWeek,
            day: familyProgress.currentDay,
            startedAt: DateTime.now(),
            updatedAt: DateTime.now(),
            lessonStartedNotificationSentAt: DateTime.now(),
          );

          transaction.set(familyActiveRef, newActiveLesson.toMap());
          debugPrint(
              'Repository startLessonForFamily initialized: familyId=$familyId, lessonId=${familyProgress.currentLessonId}, week=${familyProgress.currentWeek}, day=${familyProgress.currentDay}');

          transactionResult = StartLessonResult(
            status: StartLessonStatus.started,
            familyId: familyId,
            lessonId: familyProgress.currentLessonId,
            week: familyProgress.currentWeek,
            day: familyProgress.currentDay,
          );
        } catch (e) {
          transactionResult = StartLessonResult(
            status: StartLessonStatus.error,
            familyId: familyId,
            lessonId: '',
            week: 1,
            day: 1,
            errorMessage: 'Inner error: $e',
          );
        }
      });

      return transactionResult ??
          StartLessonResult(
            status: StartLessonStatus.error,
            familyId: familyId,
            lessonId: '',
            week: 1,
            day: 1,
            errorMessage: 'Transaction returned null result.',
          );
    } catch (e) {
      return StartLessonResult(
        status: StartLessonStatus.error,
        familyId: familyId,
        lessonId: '',
        week: 1,
        day: 1,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> advanceFamilyLesson(
      String familyId, int currentWeek, int currentDay, String mentorId) async {
    final familyActiveRef =
        _firestore.collection('family_active_lessons').doc(familyId);

    await _firestore.runTransaction((transaction) async {
      final snap = await transaction.get(familyActiveRef);
      if (!snap.exists) return;

      int nextWeek = currentWeek;
      int nextDay = currentDay;
      String nextLessonId;

      if (currentWeek == 12 && currentDay == 5) {
        return;
      } else if (currentDay == 5) {
        nextWeek = currentWeek + 1;
        nextDay = 1;
      } else {
        nextDay = currentDay + 1;
      }

      nextLessonId =
          'week${nextWeek.toString().padLeft(2, '0')}_day${nextDay.toString().padLeft(2, '0')}';

      transaction.update(familyActiveRef, {
        'week': nextWeek,
        'day': nextDay,
        'lessonId': nextLessonId,
        'lastStartedBy': mentorId,
        'updatedAt': FieldValue.serverTimestamp(),
        'lessonStartedNotificationSentAt': null,
      });
    });
  }

  Stream<FamilyActiveLessonModel?> watchFamilyActiveLesson(String familyId) {
    return _firestore
        .collection('family_active_lessons')
        .doc(familyId)
        .snapshots()
        .asyncMap((snap) async {
      if (!snap.exists || snap.data() == null) return null;
      final activeLesson = FamilyActiveLessonModel.fromMap(snap.data()!);
      final programCompleted = activeLesson.programCompleted ||
          (activeLesson.week == 12 &&
              activeLesson.day == 5 &&
              await _isFinalFamilyLessonCompleted(familyId));
      debugPrint(
          'Repository watchFamilyActiveLesson: familyId=$familyId, lessonId=${activeLesson.lessonId}, week=${activeLesson.week}, day=${activeLesson.day}');
      if (!programCompleted || activeLesson.programCompleted) {
        return activeLesson;
      }
      return FamilyActiveLessonModel(
        familyId: activeLesson.familyId,
        mentorId: activeLesson.mentorId,
        lastStartedBy: activeLesson.lastStartedBy,
        lessonId: activeLesson.lessonId,
        week: activeLesson.week,
        day: activeLesson.day,
        startedAt: activeLesson.startedAt,
        updatedAt: activeLesson.updatedAt,
        lessonStartedNotificationSentAt:
            activeLesson.lessonStartedNotificationSentAt,
        programCompleted: true,
      );
    });
  }

  Future<bool> _areAllFamilyDisciplesComplete(String familyId) async {
    final disciples = await _firestore
        .collection('users')
        .where('elijahFamilyId', isEqualTo: familyId)
        .where('role', isEqualTo: 'disciple')
        .get();
    if (disciples.docs.isEmpty) return false;

    final progressSnapshots = await Future.wait(
      disciples.docs.map(
        (disciple) =>
            _firestore.collection('user_progress').doc(disciple.id).get(),
      ),
    );
    return progressSnapshots.every((snapshot) {
      final data = snapshot.data();
      final completedLessons =
          (data?['completedLessons'] as num?)?.toInt() ?? 0;
      return data?['programCompleted'] == true || completedLessons >= 60;
    });
  }

  Future<bool> _isFinalFamilyLessonCompleted(String familyId) async {
    final attendanceId = '${familyId}_week12_day05_week12_day05';
    final attendance =
        await _firestore.collection('attendance').doc(attendanceId).get();
    if (attendance.data()?['lessonCompleted'] == true) return true;
    return _areAllFamilyDisciplesComplete(familyId);
  }

  Future<List<String>> getFamilyDisciples(String familyId) async {
    final snap = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'disciple')
        .where('elijahFamilyId', isEqualTo: familyId)
        .get();
    return snap.docs.map((doc) => doc.id).toList();
  }
}
