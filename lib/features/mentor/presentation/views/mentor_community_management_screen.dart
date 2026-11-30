import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/features/mentor/providers/mentor_providers.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';
import 'package:indiscipleship/features/mentor/domain/models/elijah_family_model.dart';
import 'package:indiscipleship/features/profile/data/models/user_profile_model.dart';
import 'package:indiscipleship/features/mentor/presentation/widgets/elijah_family_assignment_sheet.dart';
import 'package:indiscipleship/features/mentor/presentation/widgets/mentor_dashboard_header.dart';
import 'package:indiscipleship/common/widgets/app_bottom_navigation.dart';

class CommunitySearchQuery extends Notifier<String> {
  @override
  String build() => '';
  void updateQuery(String value) => state = value;
}

final communitySearchQueryProvider =
    NotifierProvider<CommunitySearchQuery, String>(CommunitySearchQuery.new);

class MentorCommunityManagementScreen extends ConsumerWidget {
  const MentorCommunityManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final searchQuery = ref.watch(communitySearchQueryProvider).toLowerCase();

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: const MentorDashboardHeader(),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 3),
      floatingActionButton: _buildSpeedDialFab(context, ref),
      body: CustomScrollView(
        slivers: [
          // Search Bar
          SliverToBoxAdapter(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: SearchBar(
                hintText: 'Search families, disciples, country, language...',
                onChanged: (value) => ref
                    .read(communitySearchQueryProvider.notifier)
                    .updateQuery(value),
                leading: const Icon(Icons.search),
                elevation: const WidgetStatePropertyAll(0),
                backgroundColor: WidgetStatePropertyAll(
                    theme.colorScheme.surfaceContainerHighest),
              ),
            ),
          ),

          // Community Overview Cards
          SliverToBoxAdapter(
            child: _CommunityOverviewCards(),
          ),

          // Elijah Families Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Text(
                'Elijah Families',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          _ElijahFamiliesSection(searchQuery: searchQuery),

          // Elisha People Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Text(
                'Elisha People',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          _ElishaPeopleSection(searchQuery: searchQuery),

          const SliverToBoxAdapter(child: SizedBox(height: 80)), // FAB padding
        ],
      ),
    );
  }

  Widget _buildSpeedDialFab(BuildContext context, WidgetRef ref) {
    // A simple floating action button for now, should be a speed dial ideally
    return FloatingActionButton.extended(
      onPressed: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (context) => const ElijahFamilyAssignmentSheet(),
        );
      },
      icon: const Icon(Icons.add),
      label: const Text('Manage'),
    );
  }
}

class _CommunityOverviewCards extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familiesAsync = ref.watch(elijahFamiliesStreamProvider);
    final peopleAsync = ref.watch(elishaPeopleStreamProvider);
    final invitesAsync = ref.watch(mentorPendingInvitesCountStreamProvider);
    final engagedAsync = ref.watch(mentorEngagedThisWeekStreamProvider);

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.5,
        children: [
          _OverviewCard(
            title: 'Elijah Families',
            value: familiesAsync.asData?.value.length.toString() ?? '-',
            icon: Icons.groups_rounded,
            onTap: () {
              // Optional: Scroll to section
            },
          ),
          _OverviewCard(
            title: 'Elisha People',
            value: peopleAsync.asData?.value.length.toString() ?? '-',
            icon: Icons.person_outline_rounded,
            onTap: () {
              // Optional: Scroll to section
            },
          ),
          _OverviewCard(
            title: 'Pending Invites',
            value: invitesAsync.asData?.value.toString() ?? '-',
            icon: Icons.mail_outline_rounded,
            onTap: () => context
                .push('/mentor-invites'), // navigate to existing Invites tab
          ),
          _OverviewCard(
            title: 'Engaged This Week',
            value: engagedAsync.asData?.value.toString() ?? '-',
            icon: Icons.local_fire_department_rounded,
            onTap: null, // Read-only for now
          ),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final VoidCallback? onTap;

  const _OverviewCard({
    required this.title,
    required this.value,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                Text(
                  value,
                  style: GoogleFonts.outfit(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            Text(
              title,
              style: GoogleFonts.manrope(
                fontSize: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ElijahFamiliesSection extends ConsumerWidget {
  final String searchQuery;

  const _ElijahFamiliesSection({required this.searchQuery});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familiesAsync = ref.watch(elijahFamiliesStreamProvider);

    return familiesAsync.when(
      data: (families) {
        final filtered = families
            .where((f) => f.familyName.toLowerCase().contains(searchQuery))
            .toList();
        if (filtered.isEmpty) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Text('No Elijah Families found.'),
            ),
          );
        }
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final family = filtered[index];
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                child: _FamilyCard(family: family),
              );
            },
            childCount: filtered.length,
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(
          child: Center(child: CircularProgressIndicator())),
      error: (e, st) =>
          SliverToBoxAdapter(child: Center(child: Text('Error: $e'))),
    );
  }
}

class _FamilyCard extends ConsumerWidget {
  final ElijahFamilyModel family;

  const _FamilyCard({required this.family});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final membersAsync = ref.watch(elijahFamilyMembersProvider(family.id));

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    family.familyName,
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      context.push('/mentor-community/family/${family.id}'),
                  child: const Text('Manage →'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            membersAsync.maybeWhen(
              data: (members) => Text('${members.length}/6 Members',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
              orElse: () => Text('${family.memberCount}/6 Members',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
            ),
            const SizedBox(height: 16),
            membersAsync.when(
              data: (members) {
                // Compute week distribution
                final dist = <int, int>{};
                for (final m in members) {
                  dist[m.currentWeek] = (dist[m.currentWeek] ?? 0) + 1;
                }
                if (dist.isEmpty) return const Text('No progress yet.');

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Week Progress:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      children: dist.entries
                          .map((e) => Text('W${e.key}:${e.value}',
                              style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant)))
                          .toList(),
                    ),
                  ],
                );
              },
              loading: () => const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2)),
              error: (e, st) => const Text('Error loading progress'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ElishaPeopleSection extends ConsumerWidget {
  final String searchQuery;

  const _ElishaPeopleSection({required this.searchQuery});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final peopleAsync = ref.watch(elishaPeopleStreamProvider);
    final familiesAsync = ref.watch(elijahFamiliesStreamProvider);

    return peopleAsync.when(
      data: (people) {
        final filtered = people.where((p) {
          final q = searchQuery;
          if (q.isEmpty) return true;
          if (p.fullName.toLowerCase().contains(q)) return true;
          if ((p.country).toLowerCase().contains(q)) return true;
          return false;
        }).toList();

        if (filtered.isEmpty) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Text('No Elisha People found.'),
            ),
          );
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final person = filtered[index];
              final familyName = familiesAsync.asData?.value
                  .firstWhere((f) => f.id == person.elijahFamilyId,
                      orElse: () => ElijahFamilyModel(
                          id: '',
                          mentorId: '',
                          familyName: 'No Elijah Family',
                          createdAt: DateTime.now(),
                          updatedAt: DateTime.now()))
                  .familyName;

              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                child: _PersonCard(
                    person: person,
                    familyName: familyName ?? 'No Elijah Family'),
              );
            },
            childCount: filtered.length,
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(
          child: Center(child: CircularProgressIndicator())),
      error: (e, st) =>
          SliverToBoxAdapter(child: Center(child: Text('Error: $e'))),
    );
  }
}

class _PersonCard extends ConsumerWidget {
  final UserProfileModel person;
  final String familyName;

  const _PersonCard({required this.person, required this.familyName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bool isUnassigned =
        person.elijahFamilyId == null || person.elijahFamilyId!.isEmpty;
    final double completion = person.weeksCompleted / 52.0;

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => context.push('/disciple-details/${person.uid}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                child: const Icon(Icons.person),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(person.fullName,
                        style: GoogleFonts.outfit(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(
                        'Week ${person.currentWeek} • Day ${person.currentDay}',
                        style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 4),
                    Text(familyName,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary)),
                    const SizedBox(height: 4),
                    Text('Current Lesson: Walking with Christ',
                        style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurfaceVariant)),
                    Text('${(completion * 100).toStringAsFixed(0)}% Completed',
                        style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _StatusChip(person: person),
                  if (isUnassigned)
                    TextButton(
                      onPressed: () async {
                        await showModalBottomSheet<bool>(
                          context: context,
                          isScrollControlled: true,
                          builder: (context) => ElijahFamilyAssignmentSheet(
                            existingFamilyLabel: 'Assign to Family',
                            newFamilyLabel: 'Create Family & Accept Disciple',
                            onAssign: (result) async {
                              if (result.familyId == null) {
                                throw Exception(
                                    'Please select an existing family.');
                              }
                              await assignDiscipleToFamilyAndNotify(ref,
                                  discipleId: person.uid,
                                  familyId: result.familyId!);
                            },
                          ),
                        );
                      },
                      child: const Text('Assign Family'),
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.only(top: 8.0, right: 8.0),
                      child: Text('Connected',
                          style: TextStyle(
                              color: Colors.green,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final UserProfileModel person;

  const _StatusChip({required this.person});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final diff = now.difference(person.updatedAt).inDays;

    Color color;
    String label;
    if (diff < 7) {
      color = Colors.green;
      label = 'On Track';
    } else if (diff < 14) {
      color = Colors.orange;
      label = 'Needs Attention';
    } else {
      color = Colors.red;
      label = 'Behind Schedule';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, color: color, size: 8),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
