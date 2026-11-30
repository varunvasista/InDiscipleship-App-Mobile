import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/journey_model.dart';
import '../models/community_update_model.dart';

class DashboardRepository {
  final FirebaseFirestore _firestore;

  DashboardRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<UserModel?> getCurrentUser(String? username) async {
    if (username != null && username.isNotEmpty) {
      final normalised = username.trim().toLowerCase();
      final userDoc =
          await _firestore.collection('users').doc(normalised).get();
      if (userDoc.exists) {
        final progressDoc =
            await _firestore.collection('user_progress').doc(normalised).get();
        return UserModel.fromFirestore(
          userDoc: userDoc,
          progressDoc: progressDoc.exists ? progressDoc : null,
        );
      }
    }

    return null;
  }

  Future<JourneyModel?> getJourney(int week, int day) async {
    final docId = '${week}_$day';
    final doc = await _firestore.collection('journeys').doc(docId).get();
    if (doc.exists) {
      return JourneyModel.fromFirestore(doc);
    }

    return null;
  }

  Future<List<CommunityUpdateModel>> getLatestCommunityUpdates() async {
    final snapshot = await _firestore
        .collection('community_updates')
        .orderBy('timestamp', descending: true)
        .limit(3)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return snapshot.docs
          .map((doc) => CommunityUpdateModel.fromFirestore(doc))
          .toList();
    }

    return [];
  }
}
