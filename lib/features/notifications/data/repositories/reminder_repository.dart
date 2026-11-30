import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:indiscipleship/features/notifications/data/models/reminder_settings_model.dart';
import 'dart:developer' as developer;

abstract class ReminderRepository {
  Stream<ReminderSettingsModel?> watchUserReminderSettings(String uid);
  Stream<ReminderSettingsModel?> watchAdminReminderDefaults();
  Future<void> updateUserReminder(
    String uid,
    String type, {
    bool? enabled,
    bool? useAdminDefault,
    int? customTimeMinutes,
  });
}

class ReminderRepositoryImpl implements ReminderRepository {
  final FirebaseFirestore _firestore;

  ReminderRepositoryImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<ReminderSettingsModel?> watchUserReminderSettings(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('settings')
        .doc('reminders')
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) return null;
      return ReminderSettingsModel.fromMap(snapshot.data());
    });
  }

  @override
  Stream<ReminderSettingsModel?> watchAdminReminderDefaults() {
    return _firestore
        .collection('settings')
        .doc('reminders')
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) return null;
      return ReminderSettingsModel.fromMap(snapshot.data());
    });
  }

  @override
  Future<void> updateUserReminder(
    String uid,
    String type, {
    bool? enabled,
    bool? useAdminDefault,
    int? customTimeMinutes,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (enabled != null) data['enabled'] = enabled;
      if (useAdminDefault != null) data['useAdminDefault'] = useAdminDefault;
      if (customTimeMinutes != null) {
        data['customTimeMinutes'] = customTimeMinutes;
      }

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('settings')
          .doc('reminders')
          .set({
        type: data,
        'timezoneOffset': DateTime.now().timeZoneOffset.inMinutes,
        'timezoneName': DateTime.now().timeZoneName,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e, st) {
      developer.log('Error updating user reminder', error: e, stackTrace: st);
      rethrow;
    }
  }
}
