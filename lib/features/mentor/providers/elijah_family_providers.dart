import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/mentor/data/repositories/elijah_family_repository.dart';
import 'package:indiscipleship/features/mentor/domain/models/elijah_family_model.dart';
import 'package:indiscipleship/features/mentor/domain/models/family_active_lesson_model.dart';
import 'package:indiscipleship/features/profile/data/models/user_profile_model.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:indiscipleship/repositories/notification_repository.dart';

final elijahFamilyRepositoryProvider = Provider<ElijahFamilyRepository>((ref) {
  return ElijahFamilyRepository();
});

final elijahFamiliesStreamProvider =
    StreamProvider<List<ElijahFamilyModel>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final mentorId = prefs.getString('current_username')?.toLowerCase() ?? '';

  if (mentorId.isEmpty) return Stream.value([]);

  return ref.read(elijahFamilyRepositoryProvider).watchFamilies(mentorId);
});

final elijahFamilyMembersProvider =
    StreamProvider.family<List<UserProfileModel>, String>((ref, familyId) {
  return ref.read(elijahFamilyRepositoryProvider).watchFamilyMembers(familyId);
});

final elijahFamilyDetailsStreamProvider =
    StreamProvider.family<ElijahFamilyModel?, String>((ref, familyId) {
  if (familyId.isEmpty) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('elijah_families')
      .doc(familyId)
      .snapshots()
      .map((doc) => doc.exists ? ElijahFamilyModel.fromFirestore(doc) : null);
});

final elishaPeopleStreamProvider =
    StreamProvider<List<UserProfileModel>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final mentorId = prefs.getString('current_username')?.toLowerCase() ?? '';

  if (mentorId.isEmpty) return Stream.value([]);

  return ref
      .read(elijahFamilyRepositoryProvider)
      .watchAllElishaPeople(mentorId);
});


final familyActiveLessonProvider =
    StreamProvider.family<FamilyActiveLessonModel?, String>(
  (ref, familyId) {
    final repository = ref.watch(elijahFamilyRepositoryProvider);
    return repository.watchFamilyActiveLesson(familyId);
  },
);


Future<FamilyChangeResult> assignDiscipleToFamilyAndNotify(
  WidgetRef ref, {
  required String discipleId,
  required String familyId,
}) async {
  final repo = ref.read(elijahFamilyRepositoryProvider);
  final result = await repo.assignDiscipleToFamily(discipleId, familyId);

  final notificationRepo = ref.read(notificationRepositoryProvider);
  await notificationRepo.sendFamilyChangeNotification(
    discipleId: result.discipleId,
    oldFamilyId: result.oldFamilyId,
    oldFamilyName: result.oldFamilyName,
    newFamilyId: result.newFamilyId,
    newFamilyName: result.newFamilyName,
  );

  // Invalidate providers for real-time UI synchronization
  ref.invalidate(elijahFamiliesStreamProvider);
  ref.invalidate(elishaPeopleStreamProvider);
  if (result.oldFamilyId != null && result.oldFamilyId!.isNotEmpty) {
    ref.invalidate(elijahFamilyMembersProvider(result.oldFamilyId!));
    ref.invalidate(elijahFamilyDetailsStreamProvider(result.oldFamilyId!));
  }
  if (result.newFamilyId != null && result.newFamilyId!.isNotEmpty) {
    ref.invalidate(elijahFamilyMembersProvider(result.newFamilyId!));
    ref.invalidate(elijahFamilyDetailsStreamProvider(result.newFamilyId!));
  }
  ref.invalidate(userNotificationsStreamProvider(result.discipleId));

  return result;
}

Future<FamilyChangeResult> removeDiscipleFromFamilyAndNotify(
  WidgetRef ref, {
  required String discipleId,
  required String familyId,
}) async {
  final repo = ref.read(elijahFamilyRepositoryProvider);
  final result = await repo.removeDiscipleFromFamily(discipleId, familyId);

  final notificationRepo = ref.read(notificationRepositoryProvider);
  await notificationRepo.sendFamilyChangeNotification(
    discipleId: result.discipleId,
    oldFamilyId: result.oldFamilyId,
    oldFamilyName: result.oldFamilyName,
    newFamilyId: result.newFamilyId,
    newFamilyName: result.newFamilyName,
  );

  // Invalidate providers for real-time UI synchronization
  ref.invalidate(elijahFamiliesStreamProvider);
  ref.invalidate(elishaPeopleStreamProvider);
  if (result.oldFamilyId != null && result.oldFamilyId!.isNotEmpty) {
    ref.invalidate(elijahFamilyMembersProvider(result.oldFamilyId!));
    ref.invalidate(elijahFamilyDetailsStreamProvider(result.oldFamilyId!));
  }
  ref.invalidate(userNotificationsStreamProvider(result.discipleId));

  return result;
}
