import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/community_event_model.dart';
import '../data/repositories/community_event_repository.dart';

final communityEventRepositoryProvider =
    Provider<CommunityEventRepository>((ref) {
  return CommunityEventRepository();
});

final upcomingCommunityEventsProvider =
    StreamProvider<List<CommunityEvent>>((ref) {
  return ref.watch(communityEventRepositoryProvider).watchUpcomingEvents();
});
