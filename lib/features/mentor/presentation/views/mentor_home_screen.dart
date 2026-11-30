import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/features/mentor/providers/mentor_providers.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/common/widgets/app_bottom_navigation.dart';
import 'package:indiscipleship/features/dashboard/presentation/widgets/app_drawer.dart';

import 'package:indiscipleship/features/notifications/presentation/providers/notification_providers.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/common/widgets/upcoming_events_carousel.dart';

import '../widgets/elijah_families_section.dart';
import '../widgets/elisha_people_section.dart';
import '../widgets/community_section.dart';

class AvailabilityUpdating extends Notifier<String?> {
  @override
  String? build() => null;

  void update(String? value) {
    state = value;
  }
}

final availabilityUpdatingProvider =
    NotifierProvider<AvailabilityUpdating, String?>(AvailabilityUpdating.new);

class MentorHomeScreen extends ConsumerWidget {
  const MentorHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/mentor-home'),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 24,
                  right: 24,
                  top: 24,
                  bottom: 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Builder(
                          builder: (drawerContext) => IconButton(
                            onPressed: () =>
                                Scaffold.of(drawerContext).openDrawer(),
                            icon: Icon(
                              Icons.menu,
                              color: theme.colorScheme.onSurface,
                            ),
                            tooltip: MaterialLocalizations.of(context)
                                .openAppDrawerTooltip,
                          ),
                        ),
                        Text(
                          'In Discipleship',
                          style: GoogleFonts.manrope(
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                            color: theme.colorScheme.onSurface,
                            letterSpacing: 0.5,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            context.push('/notifications');
                          },
                          child: unreadCount > 0
                              ? Badge(
                                  label: Text(unreadCount.toString()),
                                  backgroundColor: Colors.red,
                                  offset: const Offset(-4, 4),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color:
                                          (theme.brightness == Brightness.dark
                                              ? theme.colorScheme
                                                  .surfaceContainerHighest
                                              : Colors.white),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.notifications_none_outlined,
                                      color: theme.colorScheme.onSurface,
                                      size: 24,
                                    ),
                                  ),
                                )
                              : Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: (theme.brightness == Brightness.dark
                                        ? theme
                                            .colorScheme.surfaceContainerHighest
                                        : Colors.white),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.notifications_none_outlined,
                                    color: theme.colorScheme.onSurface,
                                    size: 24,
                                  ),
                                ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ref.watch(userProfileStreamProvider).maybeWhen(
                          data: (profile) => Text(
                            localization.welcomeName(profile.fullName),
                            style: GoogleFonts.inter(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          orElse: () => Text(
                            localization.welcomeMentor,
                            style: GoogleFonts.inter(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                    const SizedBox(height: 8),
                    Text(
                      localization.communityHeaderSubtitle,
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Availability Card
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: AvailabilityCard(),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),

            // mentor availability timing card
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: MentorAvailabilityTimingsCard(),
              ),
            ),

            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: UpcomingEventsCarousel(),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),

            // Elijah Families Section
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: ElijahFamiliesSection(),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),

            // Elisha People Section
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: ElishaPeopleSection(),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),

            // Community Section
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: CommunitySection(),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 60)),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 0),
    );
  }
}

class AvailabilityCard extends ConsumerWidget {
  const AvailabilityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    final profileAsync = ref.watch(userProfileStreamProvider);
    final updatingStatus = ref.watch(availabilityUpdatingProvider);
    final isUpdating = updatingStatus != null;

    return profileAsync.when(
      loading: () => _buildLoadingCard(context),
      error: (err, stack) => _buildErrorCard(context),
      data: (profile) {
        final currentStatus = profile.availabilityStatus.toLowerCase();
        final username = profile.username.toLowerCase();

        final isOnline = currentStatus == 'online';

        final subtitle = isOnline
            ? localization.disciplesSeeAvailable
            : localization.disciplesSeeUnavailable;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: (theme.brightness == Brightness.dark
                ? theme.colorScheme.surfaceContainerHighest
                : Colors.white),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localization.areYouAvailableToday,
                style: GoogleFonts.manrope(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    isOnline
                        ? '🟢 ${localization.online}'
                        : '⚪ ${localization.offline}',
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildOptionButton(
                      context,
                      label: localization.online,
                      emoji: '🟢',
                      isSelected: isOnline,
                      isLoading: updatingStatus == 'online',
                      onTap: isUpdating
                          ? null
                          : () async {
                              ref
                                  .read(availabilityUpdatingProvider.notifier)
                                  .update('online');
                              try {
                                await ref
                                    .read(profileRepositoryProvider)
                                    .updateAvailabilityStatus(
                                        username, 'online');
                              } catch (_) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Failed to update availability status.',
                                      ),
                                    ),
                                  );
                                }
                              } finally {
                                ref
                                    .read(availabilityUpdatingProvider.notifier)
                                    .update(null);
                              }
                            },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildOptionButton(
                      context,
                      label: localization.offline,
                      emoji: '⚪',
                      isSelected: !isOnline,
                      isLoading: updatingStatus == 'offline',
                      onTap: isUpdating
                          ? null
                          : () async {
                              ref
                                  .read(availabilityUpdatingProvider.notifier)
                                  .update('offline');
                              try {
                                await ref
                                    .read(profileRepositoryProvider)
                                    .updateAvailabilityStatus(
                                        username, 'offline');
                              } catch (_) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Failed to update availability status.',
                                      ),
                                    ),
                                  );
                                }
                              } finally {
                                ref
                                    .read(availabilityUpdatingProvider.notifier)
                                    .update(null);
                              }
                            },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadingCard(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      height: 180,
      decoration: BoxDecoration(
        color: (theme.brightness == Brightness.dark
            ? theme.colorScheme.surfaceContainerHighest
            : Colors.white),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorCard(BuildContext context) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(20),
      height: 180,
      decoration: BoxDecoration(
        color: (theme.brightness == Brightness.dark
            ? theme.colorScheme.surfaceContainerHighest
            : Colors.white),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          localization.failedLoadStatus,
          style: GoogleFonts.manrope(
            color: theme.colorScheme.error,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildOptionButton(
    BuildContext context, {
    required String label,
    required String emoji,
    required bool isSelected,
    required bool isLoading,
    required VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primaryContainer
                    .withValues(alpha: isDark ? 0.3 : 0.6)
                : theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$emoji $label',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: isSelected
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurface,
                ),
              ),
              if (isLoading) ...[
                const SizedBox(width: 8),
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ] else if (isSelected) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class MentorAvailabilityTimingsCard extends ConsumerWidget {
  const MentorAvailabilityTimingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final mentorProfileAsync = ref.watch(mentorProfileProvider);

    return mentorProfileAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stackTrace) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Unable to load your availability timings.',
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ),
      ),
      data: (mentorProfile) {
        final timings = mentorProfile?.dailyAvailableTimings ?? <String>[];

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark
                ? theme.colorScheme.surfaceContainerHighest
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          width: 1,
                          color: theme.colorScheme.primaryContainer
                              .withValues(alpha: 0.6),
                        )),
                    child: Icon(
                      Icons.access_time_rounded,
                      color: theme.colorScheme.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Your Availability Timings',
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      await context.push('/update-mentor-profile');

                      // Reload the saved profile after returning.
                      ref.invalidate(mentorProfileProvider);
                    },
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    label: const Text('Edit'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Your selected time slots for connecting with disciples.',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  height: 1.5,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              if (timings.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'No timings added yet. Tap Edit to set your availability.',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: timings.map((timing) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer
                            .withValues(alpha: isDark ? 0.15 : 0.35),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              theme.colorScheme.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 16,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            timing,
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        );
      },
    );
  }
}
