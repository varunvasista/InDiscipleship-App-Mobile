import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/family_chat_repository.dart';
import '../data/models/family_chat_model.dart';
import '../data/models/chat_message_model.dart';
import '../../profile/providers/profile_providers.dart';

final mentorFamilyChatsProvider = StreamProvider<List<FamilyChatModel>>((ref) {
  final user = ref.watch(userProfileStreamProvider).value;
  if (user == null || user.role != 'mentor') {
    return Stream.value([]);
  }

  final repository = ref.watch(familyChatRepositoryProvider);

  // Fire and forget backfill for existing families
  repository.syncMentorFamilies(user.uid, user.fullName);

  return repository.watchMentorFamilyChats(user.uid);
});

final chatClearTimeProvider =
    StreamProvider.autoDispose.family<DateTime?, String>((ref, chatId) {
  final user = ref.watch(userProfileStreamProvider).value;
  if (user == null) {
    return Stream.value(null);
  }

  final repository = ref.watch(familyChatRepositoryProvider);
  return repository.watchChatClearTime(chatId: chatId, uid: user.uid);
});

final familyMessagesProvider = StreamProvider.autoDispose
    .family<List<ChatMessageModel>, String>((ref, familyId) {
  final user = ref.watch(userProfileStreamProvider).value;
  if (user == null) {
    return Stream.value([]);
  }

  final repository = ref.watch(familyChatRepositoryProvider);
  final clearedAt = ref.watch(chatClearTimeProvider(familyId)).value;

  return repository.watchMessages(familyId, user, clearedAt: clearedAt);
});
