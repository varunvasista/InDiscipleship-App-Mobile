import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import '../data/repositories/mentor_repository.dart';
import '../domain/models/mentor_profile_model.dart';
import '../domain/models/mentor_invite_model.dart';
import '../domain/models/mentor_model.dart';
import '../domain/models/mentor_details_model.dart';
import '../domain/models/disciple_details_model.dart';
import '../../dashboard/data/models/season_models.dart';
import '../../profile/providers/profile_providers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'elijah_family_providers.dart';

final discipleDetailsProvider = StreamProvider.autoDispose
    .family<DiscipleDetailsModel?, String>((ref, discipleId) {
  return ref.watch(mentorRepositoryProvider).watchDiscipleDetails(discipleId);
});

final mentorRepositoryProvider = Provider<MentorRepository>((ref) {
  return MentorRepository(ref);
});

final mentorProfileProvider = FutureProvider<MentorProfileModel?>((ref) async {
  final repository = ref.read(mentorRepositoryProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  final username = prefs.getString('current_username');

  if (username == null || username.isEmpty) {
    return null;
  }

  return repository.getMentorProfile(username.toLowerCase());
});

final mentorCommunitySummaryProvider =
    Provider<AsyncValue<CommunitySummaryModel?>>((ref) {
  final elijahAsync = ref.watch(elijahFamiliesStreamProvider);
  final elishaAsync = ref.watch(elishaPeopleStreamProvider);
  final pendingAsync = ref.watch(mentorPendingInvitesCountStreamProvider);

  if (elijahAsync.isLoading ||
      elishaAsync.isLoading ||
      pendingAsync.isLoading) {
    return const AsyncValue.loading();
  }
  if (elijahAsync.hasError) {
    return AsyncValue.error(elijahAsync.error!, elijahAsync.stackTrace!);
  }
  if (elishaAsync.hasError) {
    return AsyncValue.error(elishaAsync.error!, elishaAsync.stackTrace!);
  }
  if (pendingAsync.hasError) {
    return AsyncValue.error(pendingAsync.error!, pendingAsync.stackTrace!);
  }

  return AsyncValue.data(CommunitySummaryModel(
    elijahFamiliesCount: elijahAsync.asData?.value.length ?? 0,
    elishaFamiliesCount: elishaAsync.asData?.value.length ?? 0,
    pendingInvitationsCount: pendingAsync.asData?.value ?? 0,
  ));
});

final mentorPendingInvitesCountStreamProvider = StreamProvider<int>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final username = prefs.getString('current_username')?.toLowerCase() ?? '';
  if (username.isEmpty) {
    return Stream.value(0);
  }
  return FirebaseFirestore.instance
      .collection('mentor_invites')
      .where('mentorId', isEqualTo: username)
      .where('status', isEqualTo: 'pending')
      .snapshots()
      .map((snapshot) => snapshot.docs.length);
});

final mentorPendingInvitesStreamProvider =
    StreamProvider<List<MentorInviteModel>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final username = prefs.getString('current_username')?.toLowerCase() ?? '';
  if (username.isEmpty) {
    return Stream.value([]);
  }
  return FirebaseFirestore.instance
      .collection('mentor_invites')
      .where('mentorId', isEqualTo: username)
      .where('status', isEqualTo: 'pending')
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => MentorInviteModel.fromFirestore(doc, '', null, ''))
          .toList());
});

final mentorEngagedThisWeekStreamProvider = Provider<AsyncValue<int>>((ref) {
  final elishaAsync = ref.watch(elishaPeopleStreamProvider);
  if (elishaAsync.isLoading) return const AsyncValue.loading();
  if (elishaAsync.hasError) {
    return AsyncValue.error(elishaAsync.error!, elishaAsync.stackTrace!);
  }

  final now = DateTime.now();
  // Find start of week (assuming Monday is start)
  final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
  final startOfWeekMidnight =
      DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);

  int engagedCount = 0;
  for (final disciple in elishaAsync.asData!.value) {
    // We assume there's a lastActivity field or similar.
    // Since we don't have that yet, we can check updatedAt as a fallback.
    // Or we just count everyone as engaged for now if they have a currentWeek.
    // Ideally UserProfileModel has `lastActivityAt`. For now, let's use `updatedAt` if > start of week.
    final lastActivity = disciple.updatedAt;
    if (lastActivity.isAfter(startOfWeekMidnight)) {
      engagedCount++;
    }
  }

  return AsyncValue.data(engagedCount);
});

class MentorJourneySummaryModel {
  final int weeksCompleted;
  final int disciplesMentored;
  final int familyCount;

  const MentorJourneySummaryModel({
    this.weeksCompleted = 0,
    this.disciplesMentored = 0,
    this.familyCount = 0,
  });
}

final mentorJourneySummaryProvider =
    Provider<AsyncValue<MentorJourneySummaryModel>>((ref) {
  final userProfileAsync = ref.watch(userProfileStreamProvider);
  final elijahAsync = ref.watch(elijahFamiliesStreamProvider);
  // We can use elishaPeopleStreamProvider for disciples mentored or the field on UserProfileModel
  final elishaAsync = ref.watch(elishaPeopleStreamProvider);

  if (userProfileAsync.isLoading ||
      elijahAsync.isLoading ||
      elishaAsync.isLoading) {
    return const AsyncValue.loading();
  }

  if (userProfileAsync.hasError) {
    return AsyncValue.error(
        userProfileAsync.error!, userProfileAsync.stackTrace!);
  }
  if (elijahAsync.hasError) {
    return AsyncValue.error(elijahAsync.error!, elijahAsync.stackTrace!);
  }
  if (elishaAsync.hasError) {
    return AsyncValue.error(elishaAsync.error!, elishaAsync.stackTrace!);
  }

  return AsyncValue.data(MentorJourneySummaryModel(
    weeksCompleted: userProfileAsync.asData?.value.weeksCompleted ?? 0,
    disciplesMentored: elishaAsync.asData?.value.length ?? 0,
    familyCount: elijahAsync.asData?.value.length ?? 0,
  ));
});

final mentorInvitesProvider =
    FutureProvider.family<List<MentorInviteModel>, InviteStatus>((ref, status) {
  return ref.watch(mentorRepositoryProvider).getMentorInvites(status: status);
});

final currentDiscipleInvitesProvider =
    StreamProvider<List<MentorInviteModel>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final username = prefs.getString('current_username')?.toLowerCase() ?? '';
  if (username.isEmpty) return Stream.value([]);
  return ref.watch(mentorRepositoryProvider).getDiscipleInvites(username);
});

class HasShownMentorReminderNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void markAsShown() {
    state = true;
  }
}

final hasShownMentorReminderProvider =
    NotifierProvider<HasShownMentorReminderNotifier, bool>(
        HasShownMentorReminderNotifier.new);

final availableMentorsProvider = StreamProvider<List<MentorModel>>((ref) {
  return ref.watch(mentorRepositoryProvider).getAvailableMentors();
});

final discipleInvitesProvider =
    StreamProvider.family<List<MentorInviteModel>, String>((ref, discipleId) {
  return ref.watch(mentorRepositoryProvider).getDiscipleInvites(discipleId);
});

final discipleMentorInviteStreamProvider =
    StreamProvider.family<MentorInviteModel?, String>((ref, mentorId) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final username = prefs.getString('current_username')?.toLowerCase() ?? '';

  if (username.isEmpty) return Stream.value(null);

  return ref
      .watch(mentorRepositoryProvider)
      .getDiscipleMentorInviteStream(username, mentorId);
});

final mentorDetailsStreamProvider =
    StreamProvider.family<MentorDetailsModel?, String>((ref, mentorId) {
  return ref.watch(mentorRepositoryProvider).getMentorDetailsStream(mentorId);
});
