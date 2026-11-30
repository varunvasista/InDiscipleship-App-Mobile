import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/shared_preferences_provider.dart';

class UserRepository {
  final FirebaseFirestore _firestore;
  final SharedPreferences _prefs;

  UserRepository({
    FirebaseFirestore? firestore,
    required SharedPreferences prefs,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _prefs = prefs;

  Future<void> updateLastAppOpenAt() async {
    try {
      final targetUid = _prefs.getString('current_username');

      if (targetUid != null) {
        final docRef = _firestore.collection('users').doc(targetUid);
        final doc = await docRef.get();

        if (doc.exists) {
          try {
            await docRef.update({
              'lastAppOpenAt': FieldValue.serverTimestamp(),
            });
          } catch (_) {
            // Ignore permission errors from mixed state testing
          }
        }
      }
    } catch (e) {
      // Log the error, do not interrupt the user
    }
  }

  Future<void> updateOnlineStatus(bool isOnline) async {
    try {
      final uid = _prefs.getString('current_username');

      if (uid != null) {
        final docRef = _firestore.collection('users').doc(uid);

        final data = <String, dynamic>{
          'isOnline': isOnline,
        };
        if (!isOnline) {
          data['lastSeen'] = FieldValue.serverTimestamp();
        }

        try {
          await docRef.update(data);
        } catch (_) {
          // Ignore permission errors from mixed state testing
        }
      }
    } catch (e) {
      // Log error quietly
    }
  }
}

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return UserRepository(prefs: prefs);
});
