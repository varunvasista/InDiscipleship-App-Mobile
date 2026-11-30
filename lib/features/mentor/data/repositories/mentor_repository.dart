import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import '../../domain/models/mentor_profile_model.dart';
import '../../domain/models/mentor_invite_model.dart';
import '../../domain/models/mentor_model.dart';
import '../../domain/models/mentor_details_model.dart';
import '../../domain/models/disciple_details_model.dart';
import 'package:indiscipleship/features/profile/data/models/user_profile_model.dart';
import 'package:indiscipleship/repositories/notification_repository.dart';
import 'package:flutter/foundation.dart';

class MentorRepository {
  final FirebaseFirestore _firestore;
  final Ref _ref;

  MentorRepository(this._ref, {FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<bool> isMentorOnline(String mentorId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(mentorId)
        .get(const GetOptions(source: Source.server));
    if (!snapshot.exists) {
      throw StateError('The assigned mentor profile could not be found.');
    }

    final data = snapshot.data()!;
    final status =
        (data['availabilityStatus'] as String? ?? '').trim().toLowerCase();
    if (status == 'online') return true;
    if (status == 'offline') return false;

    final legacyStatus = data['isOnline'];
    if (legacyStatus is bool) return legacyStatus;

    throw StateError('The assigned mentor availability is not set.');
  }

  Future<MentorProfileModel?> getMentorProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data()!.containsKey('mentorProfile')) {
        return MentorProfileModel.fromJson(
          doc.data()!['mentorProfile'] as Map<String, dynamic>,
        );
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> updateMentorProfile(
    String uid,
    MentorProfileModel profile,
  ) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'mentorProfile': profile.toJson(),
      }, SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  Future<List<MentorInviteModel>> getMentorInvites({
    required InviteStatus status,
    DocumentSnapshot? startAfter,
    int limit = 20,
  }) async {
    final prefs = _ref.read(sharedPreferencesProvider);
    final String mentorId =
        prefs.getString('current_username')?.toLowerCase() ?? '';

    if (mentorId.isEmpty) {
      return [];
    }

    Query<Map<String, dynamic>> query = _firestore
        .collection('mentor_invites')
        .where('mentorId', isEqualTo: mentorId)
        .where('status', isEqualTo: status.name);

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    final querySnapshot = await query.limit(limit).get();
    final List<MentorInviteModel> invites = [];

    for (final doc in querySnapshot.docs) {
      final data = doc.data();
      final discipleId = data['discipleId'] as String? ?? '';

      String discipleName = data['discipleName'] as String? ?? 'Disciple';
      String? profileImageUrl = data['profileImageUrl'] as String?;
      String journeyLevel = data['journeyLevel'] as String? ?? 'Level 1';

      if (data['discipleName'] == null) {
        // Fallback for older invites
        try {
          final discipleDoc =
              await _firestore.collection('users').doc(discipleId).get();
          if (discipleDoc.exists) {
            final discipleData = discipleDoc.data();
            discipleName = discipleData?['fullName'] as String? ?? 'Disciple';
            profileImageUrl = discipleData?['profileImageUrl'] as String?;
          }
        } catch (_) {}

        try {
          final progressDoc = await _firestore
              .collection('user_progress')
              .doc(discipleId)
              .get();
          if (progressDoc.exists) {
            final currentWeek = progressDoc.data()?['currentWeek'] as int? ?? 1;
            journeyLevel = 'Level $currentWeek';
          }
        } catch (_) {}
      }

      invites.add(MentorInviteModel.fromFirestore(
        doc,
        discipleName,
        profileImageUrl,
        journeyLevel,
      ));
    }

    invites.sort((a, b) => b.requestedAt.compareTo(a.requestedAt));

    return invites;
  }

  Future<void> acceptInvite(
    String inviteId, {
    String? familyId,
    String? newFamilyName,
    String? newFamilyDescription,
    int? newFamilyMaxMembers,
  }) async {
    final prefs = _ref.read(sharedPreferencesProvider);
    final String mentorId =
        prefs.getString('current_username')?.toLowerCase() ?? '';

    if (mentorId.isEmpty) {
      throw Exception("Unauthorized");
    }

    // 1. Fetch initial invite to get discipleId (outside transaction)
    final inviteDocRef = _firestore.collection('mentor_invites').doc(inviteId);
    final initialInviteSnapshot = await inviteDocRef.get();
    if (!initialInviteSnapshot.exists) {
      throw Exception("Invitation not found");
    }

    final data = initialInviteSnapshot.data()!;
    final String? discipleId = data['discipleId'] as String?;
    if (discipleId == null || discipleId.isEmpty) {
      throw Exception("Disciple ID is missing");
    }

    if (data['status'] == InviteStatus.accepted.name) {
      return; // Already accepted
    }

    if ((familyId == null || familyId.isEmpty) &&
        (newFamilyName == null || newFamilyName.isEmpty)) {
      throw Exception(
          "You must assign the disciple to an Elijah Family to accept the invitation.");
    }

    String? normalizedNewFamilyName;
    if (newFamilyName != null && newFamilyName.isNotEmpty) {
      normalizedNewFamilyName =
          newFamilyName.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (normalizedNewFamilyName.length < 3 ||
          normalizedNewFamilyName.length > 50) {
        throw Exception("Family name must be between 3 and 50 characters.");
      }

      final existingSnap = await _firestore
          .collection('elijah_families')
          .where('mentorId', isEqualTo: mentorId)
          .where('isActive', isEqualTo: true)
          .get();

      final normalizedCheck = normalizedNewFamilyName.toLowerCase();
      for (var doc in existingSnap.docs) {
        final existingName = (doc.data()['familyName'] as String? ?? '')
            .trim()
            .replaceAll(RegExp(r'\s+'), ' ');
        if (existingName.toLowerCase() == normalizedCheck) {
          throw Exception("An Elijah Family with this name already exists.");
        }
      }
    }

    // 2. Query other active invites (outside transaction) to get their DocumentReferences
    final activeInvitesSnapshot = await _firestore
        .collection('mentor_invites')
        .where('discipleId', isEqualTo: discipleId)
        .where('status', whereIn: [
      InviteStatus.pending.name,
      InviteStatus.accepted.name
    ]).get();

    // 3. Perform atomic updates inside the transaction
    await _firestore.runTransaction((transaction) async {
      // Re-fetch invite to lock it
      final inviteSnapshot = await transaction.get(inviteDocRef);
      if (!inviteSnapshot.exists) {
        throw Exception("Invitation not found");
      }

      final currentData = inviteSnapshot.data()!;
      if (currentData['status'] == InviteStatus.accepted.name) {
        return; // Already accepted
      }

      // Fetch new mentor
      final mentorDocRef = _firestore.collection('users').doc(mentorId);
      final mentorSnapshot = await transaction.get(mentorDocRef);
      if (!mentorSnapshot.exists) {
        throw Exception("Mentor not found");
      }
      final mentorData = mentorSnapshot.data()!;

      final activeDisciplesCount =
          mentorData['activeDisciplesCount'] as int? ?? 0;

      final mentorName = mentorData['fullName'] as String? ?? mentorId;
      final mentorCommunityId = mentorData['communityId'] ??
          (mentorData['mentorProfile'] is Map
              ? (mentorData['mentorProfile'] as Map)['communityId']
              : null);

      // Fetch disciple
      final discipleDocRef = _firestore.collection('users').doc(discipleId);
      final discipleSnapshot = await transaction.get(discipleDocRef);

      if (!discipleSnapshot.exists) {
        throw Exception("Disciple not found");
      }

      final discipleData = discipleSnapshot.data()!;
      final discipleName = discipleData['fullName'] as String? ?? 'A disciple';
      final currentMentorId = discipleData['mentorId'] as String?;

      // Fetch old mentor (if changing mentor)
      DocumentSnapshot? oldMentorSnapshot;
      DocumentReference? oldMentorRef;
      if (currentMentorId != null &&
          currentMentorId.isNotEmpty &&
          currentMentorId != mentorId) {
        oldMentorRef = _firestore.collection('users').doc(currentMentorId);
        oldMentorSnapshot = await transaction.get(oldMentorRef);
      }

      // Fetch family if adding to existing
      DocumentSnapshot? familySnap;
      DocumentReference? familyRef;
      if (familyId != null && familyId.isNotEmpty) {
        familyRef = _firestore.collection('elijah_families').doc(familyId);
        familySnap = await transaction.get(familyRef);
      }

      // ---- WRITES ----
      final now = FieldValue.serverTimestamp();

      // Handle old mentor updates
      if (oldMentorSnapshot != null &&
          oldMentorSnapshot.exists &&
          oldMentorRef != null) {
        final oldMentorData = oldMentorSnapshot.data() as Map<String, dynamic>;
        final oldActiveCount =
            oldMentorData['activeDisciplesCount'] as int? ?? 0;
        if (oldActiveCount > 0) {
          transaction.update(oldMentorRef, {
            'activeDisciplesCount': oldActiveCount - 1,
          });
        }

        final oldMentorNotificationRef =
            _firestore.collection('notifications').doc();
        transaction.set(oldMentorNotificationRef, {
          'uid': currentMentorId,
          'title': 'Mentorship Transferred',
          'message':
              '$discipleName has chosen to continue their discipleship journey with another mentor. Their mentorship has now been transferred.',
          'type': 'system',
          'isRead': false,
          'createdAt': now,
        });
      }

      // Increment new mentor counters
      final disciplesMentored = mentorData['disciplesMentored'] as int? ?? 0;
      transaction.update(mentorDocRef, {
        'activeDisciplesCount': activeDisciplesCount + 1,
        'disciplesMentored': disciplesMentored + 1,
      });

      // Update current invitation status
      transaction.update(inviteDocRef, {
        'status': InviteStatus.accepted.name,
        'acceptedAt': now,
        'respondedAt': now,
        'respondedBy': mentorId,
        'updatedAt': now,
      });

      // Cancel other pending and accepted invitations using the references we fetched earlier
      for (var doc in activeInvitesSnapshot.docs) {
        if (doc.id != inviteId) {
          transaction.update(doc.reference, {
            'status': InviteStatus.cancelled.name,
            'cancelReason': 'Mentor already assigned',
            'updatedAt': now,
          });
        }
      }

      // Link disciple to new mentor and update community
      final Map<String, dynamic> discipleUpdates = {
        'mentorConnected': true,
        'journeyType': 'with_mentor',
        'mentorId': mentorId,
        'mentorName': mentorName,
        'mentorConnectedAt': now,
        'mentorRequestStatus': 'accepted',
        'mentorAcceptanceSeen': false,
        'updatedAt': now,
      };

      if (currentMentorId != null &&
          currentMentorId.isNotEmpty &&
          currentMentorId != mentorId) {
        // Leaving old mentor's community
        if (mentorCommunityId != null) {
          discipleUpdates['communityId'] = mentorCommunityId;
        } else {
          discipleUpdates['communityId'] = FieldValue.delete();
        }
        discipleUpdates['familyIds'] = FieldValue.delete();
        discipleUpdates['flockIds'] = FieldValue.delete();
      }

      // Handle Elijah Family Assignment
      String? assignedFamilyName;

      if (familyId != null && familyId.isNotEmpty) {
        // Add to existing family
        if (familySnap != null && familySnap.exists) {
          final familyData = familySnap.data() as Map<String, dynamic>;
          assignedFamilyName = familyData['familyName'] as String?;
          final memberCount = familyData['memberCount'] as int? ?? 0;
          final maxMembers = familyData['maxMembers'] as int? ?? 6;

          if (memberCount >= maxMembers) {
            throw Exception(
                "This Elijah Family has reached its maximum capacity.");
          }

          final currentFamilyId =
              discipleSnapshot.data()?['elijahFamilyId'] as String?;

          if (currentFamilyId != familyId) {
            transaction.update(familyRef!, {
              'memberCount': memberCount + 1,
              'updatedAt': now,
              'lastActivityAt': now,
            });
          }
          discipleUpdates['elijahFamilyId'] = familyId;
        }
      } else if (normalizedNewFamilyName != null &&
          normalizedNewFamilyName.isNotEmpty) {
        // Create new family
        assignedFamilyName = normalizedNewFamilyName;
        final newFamilyRef = _firestore.collection('elijah_families').doc();
        transaction.set(newFamilyRef, {
          'mentorId': mentorId,
          'familyName': normalizedNewFamilyName,
          'description': newFamilyDescription,
          'memberCount': 1,
          'maxMembers': newFamilyMaxMembers ?? 6,
          'createdAt': now,
          'updatedAt': now,
          'isActive': true,
          'lastActivityAt': now,
          'createdBy': mentorId,
        });
        discipleUpdates['elijahFamilyId'] = newFamilyRef.id;
      }

      transaction.update(discipleDocRef, discipleUpdates);

      // We cancel all other pending/accepted requests the disciple has (if any)
      for (var doc in activeInvitesSnapshot.docs) {
        if (doc.id != inviteId) {
          transaction.update(doc.reference, {
            'status': InviteStatus.cancelled.name,
            'updatedAt': now,
          });
        }
      }

      transaction.update(inviteDocRef, {
        'status': InviteStatus.accepted.name,
        'acceptedAt': now,
        'respondedAt': now,
        'respondedBy': mentorId,
        'updatedAt': now,
        'assignedFamilyId': discipleUpdates['elijahFamilyId'],
        'assignedFamilyName': assignedFamilyName,
      });

      // Notify new mentor (in-app only, no push needed usually)
      final newMentorNotificationRef =
          _firestore.collection('notifications').doc();
      transaction.set(newMentorNotificationRef, {
        'uid': mentorId,
        'title': 'New Disciple',
        'message': 'You are now the mentor for $discipleName.',
        'type': 'system',
        'isRead': false,
        'createdAt': now,
      });
    });

    // Send disciple notification after transaction commits successfully
    try {
      final discipleDoc =
          await _firestore.collection('users').doc(discipleId).get();
      if (discipleDoc.exists) {
        final disciple = UserProfileModel.fromFirestore(
            discipleDoc.data()!..putIfAbsent('uid', () => discipleDoc.id));

        final notificationRepo = _ref.read(notificationRepositoryProvider);
        await notificationRepo.sendNotification(
          recipient: disciple,
          type: NotificationType.mentorAccepted,
          title: 'Mentor Request Accepted',
          body:
              'Your mentor has accepted your request. You can now begin your discipleship journey.',
          payload: {
            'mentorId': mentorId,
            'familyId': familyId ?? '',
            'screen': 'mentor',
          },
        );
      }
    } catch (e) {
      debugPrint('Error sending mentor acceptance notification: $e');
    }
  }

  Future<void> rejectInvite(String inviteId) async {
    final prefs = _ref.read(sharedPreferencesProvider);
    final String mentorId =
        prefs.getString('current_username')?.toLowerCase() ?? '';

    if (mentorId.isEmpty) {
      throw Exception("Unauthorized");
    }

    final inviteDocRef = _firestore.collection('mentor_invites').doc(inviteId);
    await inviteDocRef.update({
      'status': InviteStatus.rejected.name,
      'respondedAt': FieldValue.serverTimestamp(),
      'respondedBy': mentorId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<MentorModel>> getAvailableMentors() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'mentor')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final List<MentorModel> mentors = [];
      for (final doc in snapshot.docs) {
        try {
          final data = doc.data();

          // Backward compatibility: Old mentors won't have these fields, so they default to true.
          // Newly promoted mentors explicitly have these set to false until they update their profile.
          final bool isAvailable = data['mentorAvailable'] ?? true;
          final bool isProfileCompleted =
              data['mentorProfileCompleted'] ?? true;

          if (!isAvailable || !isProfileCompleted) continue;

          List<String> languageKeys = [];
          if (data['languages'] is List) {
            languageKeys = List<String>.from(data['languages'] as List);
          } else if (data['language'] is String &&
              (data['language'] as String).isNotEmpty) {
            languageKeys = [data['language'] as String];
          } else {
            languageKeys = ['English'];
          }

          final profileMap =
              data['mentorProfile'] as Map<String, dynamic>? ?? {};

          final name = data['fullName'] as String? ?? doc.id;
          final title = profileMap['title'] as String? ??
              data['title'] as String? ??
              'Mentor';
          final yearsOfExp = profileMap['yearsOfExperience'] as int? ??
              data['yearsOfExperience'] as int? ??
              0;
          final aboutText = profileMap['aboutYourself'] as String? ??
              data['about'] as String? ??
              '';
          final availability = (data['availabilityStatus'] as String? ??
                  ((data['isOnline'] as bool? ?? false) ? 'online' : 'offline'))
              .trim()
              .toLowerCase();
          final regionVal = profileMap['region'] as String? ??
              data['region'] as String? ??
              '';
          final countryVal = profileMap['country'] as String? ??
              data['country'] as String? ??
              '';

          final acceptingNew = data['acceptingNewDisciples'] as bool? ?? true;

          final isOnline = availability == 'online';
          final lastSeenTs = data['lastSeen'] as Timestamp?;

          mentors.add(MentorModel(
            id: doc.id,
            name: name,
            roleKey: title,
            yearsOfExperience: yearsOfExp,
            languageKeys: languageKeys,
            quoteKey: aboutText,
            profileImageUrl: data['profileImageUrl'] as String?,
            contentKey: availability,
            region: regionVal,
            country: countryVal,
            acceptingNewDisciples: acceptingNew,
            isOnline: isOnline,
            lastSeen: lastSeenTs?.toDate(),
          ));
        } catch (_) {
          // Skip mapping errors for single document to avoid crashing the whole list
        }
      }
      return mentors;
    });
  }

  Future<void> sendMentorInvite({
    required String mentorId,
    required String discipleId,
    String message = '',
  }) async {
    if (discipleId == mentorId) {
      throw Exception("Cannot send a mentor request to yourself.");
    }

    final docId = '${discipleId}_$mentorId';
    final docRef = _firestore.collection('mentor_invites').doc(docId);

    await _firestore.runTransaction((transaction) async {
      // Validation: Check mentor status
      final mentorDocRef = _firestore.collection('users').doc(mentorId);
      final mentorSnapshot = await transaction.get(mentorDocRef);

      if (!mentorSnapshot.exists) {
        throw Exception("Mentor not found.");
      }

      final mentorData = mentorSnapshot.data()!;
      if (mentorData['role'] != 'mentor' ||
          mentorData['isActive'] != true ||
          mentorData['acceptingNewDisciples'] == false) {
        throw Exception(
            "This mentor is not currently accepting new disciples.");
      }

      final inviteSnapshot = await transaction.get(docRef);

      // READ disciple (must be done before any writes)
      final discipleDocRef = _firestore.collection('users').doc(discipleId);
      final discipleSnapshot = await transaction.get(discipleDocRef);
      String discipleName = 'A disciple';
      String? profileImageUrl;
      if (discipleSnapshot.exists) {
        final data = discipleSnapshot.data();
        discipleName = data?['fullName'] as String? ?? 'A disciple';
        profileImageUrl = data?['profileImageUrl'] as String?;
      }

      final progressDocRef =
          _firestore.collection('user_progress').doc(discipleId);
      final progressSnapshot = await transaction.get(progressDocRef);
      String journeyLevel = 'Level 1';
      if (progressSnapshot.exists) {
        final currentWeek =
            progressSnapshot.data()?['currentWeek'] as int? ?? 1;
        journeyLevel = 'Level $currentWeek';
      }

      final now = FieldValue.serverTimestamp();
      bool requestSent = false;

      if (inviteSnapshot.exists) {
        final data = inviteSnapshot.data()!;
        final status = data['status'] as String?;
        if (status == InviteStatus.pending.name ||
            status == InviteStatus.accepted.name) {
          // Do nothing
          return;
        } else {
          // Re-request
          transaction.update(docRef, {
            'status': InviteStatus.pending.name,
            'requestedAt': now,
            'updatedAt': now,
            'message': message,
            'discipleName': discipleName,
            'profileImageUrl': profileImageUrl,
            'journeyLevel': journeyLevel,
          });
          requestSent = true;
        }
      } else {
        // Create new invite
        transaction.set(docRef, {
          'inviteId': docId,
          'mentorId': mentorId,
          'discipleId': discipleId,
          'status': InviteStatus.pending.name,
          'requestedAt': now,
          'createdAt': now,
          'updatedAt': now,
          'message': message,
          'discipleName': discipleName,
          'profileImageUrl': profileImageUrl,
          'journeyLevel': journeyLevel,
        });
        requestSent = true;
      }

      if (requestSent) {
        final notificationRef = _firestore.collection('notifications').doc();
        transaction.set(notificationRef, {
          'uid': mentorId,
          'title': 'New Mentor Request',
          'message': '$discipleName has requested you as their mentor.',
          'type': 'mentor_invite',
          'isRead': false,
          'createdAt': now,
        });
      }
    });
  }

  Stream<List<MentorInviteModel>> getDiscipleInvites(String discipleId) {
    if (discipleId.isEmpty) return Stream.value([]);

    return _firestore
        .collection('mentor_invites')
        .where('discipleId', isEqualTo: discipleId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return MentorInviteModel.fromFirestore(
            doc, 'Disciple', null, 'Level 1');
      }).toList();
    });
  }

  Stream<MentorInviteModel?> getDiscipleMentorInviteStream(
      String discipleId, String mentorId) {
    if (discipleId.isEmpty || mentorId.isEmpty) return Stream.value(null);

    return _firestore
        .collection('mentor_invites')
        .where('discipleId', isEqualTo: discipleId)
        .where('mentorId', isEqualTo: mentorId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;

      final docs = snapshot.docs.toList();
      docs.sort((a, b) {
        final statusA = a.data()['status'] as String? ?? '';
        final statusB = b.data()['status'] as String? ?? '';
        if (statusA == InviteStatus.accepted.name) return -1;
        if (statusB == InviteStatus.accepted.name) return 1;
        if (statusA == InviteStatus.pending.name) return -1;
        if (statusB == InviteStatus.pending.name) return 1;
        return 0;
      });
      return MentorInviteModel.fromFirestore(
          docs.first, 'Disciple', null, 'Level 1');
    });
  }

  Stream<DiscipleDetailsModel?> watchDiscipleDetails(String discipleId) {
    return _firestore
        .collection('users')
        .doc(discipleId)
        .snapshots()
        .asyncMap((doc) async {
      if (!doc.exists) return null;
      final data = doc.data()!;

      String? familyName;
      final familyId = data['elijahFamilyId'] as String?;
      if (familyId != null && familyId.isNotEmpty) {
        final familySnap =
            await _firestore.collection('elijah_families').doc(familyId).get();
        if (familySnap.exists) {
          familyName = familySnap.data()?['familyName'] as String?;
        }
      }

      final progressSnap =
          await _firestore.collection('user_progress').doc(discipleId).get();
      if (progressSnap.exists) {
        final progData = progressSnap.data()!;
        data['currentWeek'] = progData['currentWeek'];
        data['currentDay'] = progData['currentDay'];
        if (progData.containsKey('completionPercentage')) {
          data['completionPercentage'] = progData['completionPercentage'];
        }
        if (progData.containsKey('currentLessonId')) {
          data['currentLesson'] = progData['currentLessonId'];
        }
      }
      return DiscipleDetailsModel.fromFirestore(data, doc.id,
          familyName: familyName);
    });
  }

  Stream<MentorDetailsModel?> getMentorDetailsStream(String mentorId) {
    return _firestore.collection('users').doc(mentorId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return MentorDetailsModel.fromFirestore(doc);
    });
  }
}
