import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/special_session_repository.dart';
import '../data/models/special_session_request_model.dart';
import '../../profile/providers/profile_providers.dart';
import 'package:indiscipleship/models/attendance_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

final specialSessionRepositoryProvider =
    Provider<SpecialSessionRepository>((ref) {
  return SpecialSessionRepository();
});

final mentorSpecialSessionRequestsProvider =
    StreamProvider<List<SpecialSessionRequestModel>>((ref) {
  final profileAsync = ref.watch(userProfileStreamProvider);
  if (profileAsync.isLoading) return const Stream.empty();
  if (profileAsync.hasError) {
    return Stream.error(profileAsync.error!, profileAsync.stackTrace!);
  }
  final profile = profileAsync.value;
  if (profile == null || profile.role != 'mentor') return Stream.value([]);
  return ref
      .watch(specialSessionRepositoryProvider)
      .watchMentorRequests(profile.uid);
});

final absentFamilyLessonsProvider = StreamProvider.family<
    List<FamilyAttendanceModel>,
    ({String familyId, String discipleId})>((ref, args) {
  final firebaseUid = FirebaseAuth.instance.currentUser?.uid;
  if (firebaseUid == null || firebaseUid.isEmpty) {
    return Stream.error(StateError('Sign in to view absent chapters.'));
  }
  return ref.watch(specialSessionRepositoryProvider).watchAbsentLessons(
        familyId: args.familyId,
        discipleId: args.discipleId,
        discipleFirebaseUid: firebaseUid,
      );
});

final discipleSpecialSessionRequestsProvider =
    StreamProvider<List<SpecialSessionRequestModel>>((ref) {
  final profileAsync = ref.watch(userProfileStreamProvider);
  if (profileAsync.isLoading) return const Stream.empty();
  if (profileAsync.hasError) {
    return Stream.error(profileAsync.error!, profileAsync.stackTrace!);
  }
  final profile = profileAsync.value;
  if (profile == null || profile.uid.isEmpty) return Stream.value([]);
  return ref
      .watch(specialSessionRepositoryProvider)
      .watchDiscipleRequests(profile.uid);
});
