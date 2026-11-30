import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user_profile_model.dart';

class ProfileRepository {
  final FirebaseFirestore _firestore;

  ProfileRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<UserProfileModel> getUserProfile(String uid) async {
    try {
      debugPrint('Reading:\nusers/$uid');
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null) data['uid'] = doc.id;
        return UserProfileModel.fromFirestore(data);
      }
    } catch (e) {
      debugPrint('ERROR reading users/$uid: $e');
      // In case of error (e.g., no network, permission denied), fallback to guest
    }

    // Fallback if doc doesn't exist or an error occurs
    return UserProfileModel(
      fullName: 'Guest',
      username: 'Guest',
      language: 'English',
      journeyType: '',
    );
  }

  Stream<UserProfileModel> getUserProfileStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists) {
        final data = doc.data();
        if (data != null) data['uid'] = doc.id;
        return UserProfileModel.fromFirestore(data);
      }
      return UserProfileModel(
        fullName: 'Guest',
        username: 'Guest',
        language: 'English',
        journeyType: '',
      );
    });
  }

  Future<void> updateFullName(String uid, String newFullName) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'fullName': newFullName,
      }, SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateJourneyType(String uid, String journeyType) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'journeyType': journeyType,
      }, SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markMentorAcceptanceSeen(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'mentorAcceptanceSeen': true,
      }, SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateRole(String uid, String role) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'role': role,
      }, SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> switchJourneyToWithoutMentor(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'journeyType': 'without_mentor',
        'mentorId': FieldValue.delete(),
      }, SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> switchJourneyToWithMentor(String uid, String mentorId) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'journeyType': 'with_mentor',
        'mentorId': mentorId,
      }, SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateAvailabilityStatus(String uid, String status) async {
    final normalizedStatus = status.trim().toLowerCase();
    if (normalizedStatus != 'online' && normalizedStatus != 'offline') {
      throw ArgumentError.value(status, 'status', 'Must be online or offline.');
    }

    try {
      await _firestore.collection('users').doc(uid).set({
        'availabilityStatus': normalizedStatus,
        'isOnline': normalizedStatus == 'online',
        'availabilityUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }
}
