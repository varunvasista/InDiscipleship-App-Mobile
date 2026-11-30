import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/common/widgets/app_bottom_navigation.dart';
import 'package:indiscipleship/features/mentor/presentation/widgets/mentor_dashboard_header.dart';
import 'package:indiscipleship/features/dashboard/presentation/widgets/app_drawer.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import '../../domain/models/mentor_invite_model.dart';
import '../../providers/mentor_providers.dart';
import '../widgets/mentor_invite_card.dart';
import '../widgets/mentor_invite_loading_card.dart';
import '../widgets/mentor_invite_error_card.dart';

class MentorInvitesScreen extends ConsumerWidget {
  const MentorInvitesScreen({super.key});


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: const MentorDashboardHeader(showDrawer: true),
        drawer: const AppDrawer(currentRoute: '/mentor-invites'),
        bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),
        body: SafeArea(
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: 24,
                      right: 24,
                      top: 24,
                      bottom: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        Text(
                          l10n.invitesTitle,
                          style: GoogleFonts.inter(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.invitesSubtitle,
                          style: GoogleFonts.manrope(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverTabBarDelegate(
                    TabBar(
                      labelColor: theme.colorScheme.primary,
                      unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                      indicatorColor: theme.colorScheme.primary,
                      indicatorWeight: 3,
                      labelStyle: GoogleFonts.manrope(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      unselectedLabelStyle: GoogleFonts.manrope(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                      tabs: [
                        Tab(text: l10n.pendingTab),
                        Tab(text: l10n.acceptedTab),
                        Tab(text: l10n.rejectedTab),
                      ],
                    ),
                    theme.colorScheme.surface,
                  ),
                ),
              ];
            },
            body: const TabBarView(
              children: [
                _InvitesTabContent(status: InviteStatus.pending),
                _InvitesTabContent(status: InviteStatus.accepted),
                _InvitesTabContent(status: InviteStatus.rejected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final Color backgroundColor;

  _SliverTabBarDelegate(this.tabBar, this.backgroundColor);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: backgroundColor,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return false;
  }
}

class _InvitesTabContent extends StatefulWidget {
  final InviteStatus status;

  const _InvitesTabContent({
    required this.status,
  });

  @override
  State<_InvitesTabContent> createState() => _InvitesTabContentState();
}

class _InvitesTabContentState extends State<_InvitesTabContent>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Consumer(
      builder: (context, ref, child) {
        final invitesAsync = ref.watch(mentorInvitesProvider(widget.status));
        final l10n = AppLocalizations.of(context)!;

        return invitesAsync.when(
          loading: () => ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: 3,
            itemBuilder: (context, index) => const MentorInviteLoadingCard(),
          ),
          error: (e, st) => Padding(
            padding: const EdgeInsets.all(24.0),
            child: Center(
              child: MentorInviteErrorCard(
                onRetry: () =>
                    ref.invalidate(mentorInvitesProvider(widget.status)),
              ),
            ),
          ),
          data: (invites) {
            Widget content;
            if (invites.isEmpty) {
              content = LayoutBuilder(
                builder: (context, constraints) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Container(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(
                        child: _buildEmptyState(context, l10n),
                      ),
                    ),
                  ],
                ),
              );
            } else {
              content = ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                itemCount: invites.length,
                itemBuilder: (context, index) {
                  final invite = invites[index];
                  return MentorInviteCard(invite: invite);
                },
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(mentorInvitesProvider(widget.status));
                try {
                  await ref.read(mentorInvitesProvider(widget.status).future);
                } catch (_) {}
              },
              child: content,
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    switch (widget.status) {
      case InviteStatus.pending:
        return EmptyStateView(
          title: l10n.noPendingInvitations,
          subtitle: l10n.noPendingInvitationsSubtitle,
        );
      case InviteStatus.accepted:
        return EmptyStateView(
          title: l10n.noAcceptedDisciples,
          subtitle: l10n.noAcceptedDisciplesSubtitle,
        );
      case InviteStatus.rejected:
        return EmptyStateView(
          title: l10n.noRejectedRequests,
          subtitle: l10n.noRejectedRequestsSubtitle,
        );
      case InviteStatus.cancelled:
        return EmptyStateView(
          title: 'No cancelled requests', // You might want to localize this
          subtitle:
              'There are no cancelled requests.', // You might want to localize this
        );
    }
  }
}

class EmptyStateView extends StatelessWidget {
  final String title;
  final String? subtitle;

  const EmptyStateView({
    super.key,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.mail_outline_rounded,
              size: 72,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
