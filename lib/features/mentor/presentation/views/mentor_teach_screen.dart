import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/common/widgets/app_bottom_navigation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/navigation/navigation_helper.dart';
import 'package:indiscipleship/features/mentor/domain/models/elijah_family_model.dart';
import 'package:indiscipleship/features/mentor/domain/models/start_lesson_result.dart';
import 'package:indiscipleship/features/mentor/presentation/widgets/mentor_family_progress_card.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/repositories/notification_repository.dart';
import 'package:indiscipleship/features/mentor/presentation/widgets/mentor_dashboard_header.dart';
import 'package:indiscipleship/features/dashboard/presentation/widgets/app_drawer.dart';

class MentorTeachScreen extends ConsumerStatefulWidget {
  const MentorTeachScreen({super.key});

  @override
  ConsumerState<MentorTeachScreen> createState() => _MentorTeachScreenState();
}

class _MentorTeachScreenState extends ConsumerState<MentorTeachScreen> {
  bool _isLoading = true;
  List<ElijahFamilyModel> _families = [];
  bool _isStartingLesson = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFamilies();
  }

  Future<void> _loadFamilies() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final profile = await ref.read(userProfileStreamProvider.future);
      final repo = ref.read(elijahFamilyRepositoryProvider);
      final families = await repo.getMentorFamilies(profile.uid);

      setState(() {
        _families = families;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _showStartLessonDialog(ElijahFamilyModel family, String mentorId) {
    final activeLesson = ref.read(familyActiveLessonProvider(family.id)).value;
    if (activeLesson?.programCompleted == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All 12 weeks completed.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Start Lesson?',
            style: GoogleFonts.manrope(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Do you want to start teaching today\'s lesson for "${family.familyName}"?\n\nYour Elijah Family will immediately be notified.',
            style: GoogleFonts.manrope(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _startLesson(family, mentorId);
              },
              child: const Text('Start Lesson'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _startLesson(ElijahFamilyModel family, String mentorId) async {
    setState(() => _isStartingLesson = true);

    try {
      final repo = ref.read(elijahFamilyRepositoryProvider);
      final result = await repo.startLessonForFamily(
          mentorId: mentorId, familyId: family.id);

      debugPrint(
          'Start Button Navigation: lessonId=${result.lessonId}, week=${result.week}, day=${result.day}');

      if (result.status == StartLessonStatus.alreadyStarted) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'This lesson has already been started for this Elijah Family. Opening the current lesson…')),
        );
        NavigationHelper.goToTeachingLesson(
          context,
          week: result.week,
          day: result.day,
          lessonId: result.lessonId,
          familyId: family.id,
        );
      } else if (result.status == StartLessonStatus.completed) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All 12 weeks completed.')),
        );
      } else if (result.status == StartLessonStatus.started) {
        if (!mounted) return;
        NavigationHelper.goToTeachingLesson(
          context,
          week: result.week,
          day: result.day,
          lessonId: result.lessonId,
          familyId: family.id,
        );

        final notificationRepo = ref.read(notificationRepositoryProvider);
        // Dispatch notifications asynchronously without awaiting
        try {
          notificationRepo.sendLessonStartedNotification(
            mentorId: mentorId,
            familyId: family.id,
            lessonId: result.lessonId,
            week: result.week,
            day: result.day,
          );
        } catch (e) {
          // Fire and forget, errors are logged internally in the repo
        }

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lesson successfully started for the family!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${result.errorMessage}')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isStartingLesson = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profileAsync = ref.watch(userProfileStreamProvider);

    return Scaffold(
      appBar: const MentorDashboardHeader(showDrawer: true),
      drawer: const AppDrawer(currentRoute: '/mentor-teach'),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 2),
      body: Stack(
        children: [
          profileAsync.when(
            data: (profile) {
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'Start today\'s lesson with one of your Elijah Families.',
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  if (_isLoading)
                    const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_error != null)
                    SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_error!),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadFamilies,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (_families.isEmpty)
                    SliverFillRemaining(
                      child: Center(
                        child: Text(
                          'You don\'t have any Elijah Families yet.',
                          style: GoogleFonts.manrope(
                            fontSize: 16,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final family = _families[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16.0, vertical: 8.0),
                            child: Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                              child: Consumer(
                                builder: (context, cardRef, _) {
                                  final activeLesson = cardRef
                                      .watch(
                                          familyActiveLessonProvider(family.id))
                                      .value;
                                  final isCompleted =
                                      activeLesson?.programCompleted == true;
                                  return InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: isCompleted
                                        ? null
                                        : () => _showStartLessonDialog(
                                            family, profile.uid),
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                          top: 16.0,
                                          left: 16,
                                          right: 16,
                                          bottom: 8),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                width: 48,
                                                height: 48,
                                                decoration: BoxDecoration(
                                                  color: theme.colorScheme
                                                      .primaryContainer,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  Icons.group_rounded,
                                                  color: theme.colorScheme
                                                      .onPrimaryContainer,
                                                ),
                                              ),
                                              const SizedBox(width: 16),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      family.familyName,
                                                      style:
                                                          GoogleFonts.manrope(
                                                        fontSize: 18,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      '${family.memberCount} members',
                                                      style:
                                                          GoogleFonts.manrope(
                                                        color: theme.colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (!isCompleted)
                                                Icon(
                                                  Icons.chevron_right_rounded,
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          MentorFamilyProgressCard(
                                              familyId: family.id),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                        childCount: _families.length,
                      ),
                    ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Error: $e')),
          ),
          if (_isStartingLesson)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}
