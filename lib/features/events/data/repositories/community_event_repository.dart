import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/community_event_model.dart';

class CommunityEventRepository {
  final FirebaseFirestore _firestore;

  CommunityEventRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<CommunityEvent>> watchUpcomingEvents() {
    final now = DateTime.now();
    return _firestore
        .collection('events')
        .where(
          'eventDateTime',
          isGreaterThanOrEqualTo: Timestamp.fromDate(now),
        )
        .orderBy('eventDateTime')
        .snapshots()
        .map((snapshot) => filterUpcomingEvents(
              snapshot.docs.map(CommunityEvent.fromFirestore),
              now: now,
            ));
  }
}
