import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../profile/providers/profile_providers.dart';
import '../../../mentor/providers/elijah_family_providers.dart';
import 'mentor_community_screen.dart';
import 'student_family_community_screen.dart';
import 'package:indiscipleship/features/dashboard/presentation/widgets/dashboard_header.dart';
import '../../../../common/widgets/app_bottom_navigation.dart';

class CommunityScreen extends ConsumerWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);

    return profileAsync.when(
      data: (user) {
        if (user.role == 'mentor') {
          return const MentorCommunityScreen();
        } else {
          final familyId = user.elijahFamilyId;
          if (familyId == null || familyId.isEmpty) {
            return Scaffold(
              appBar: const DashboardHeader(),
              bottomNavigationBar: const AppBottomNavigation(currentIndex: 3),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.groups_outlined,
                        size: 64,
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Not in a Family Yet',
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You are not a member of an Elijah Family yet.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final familyAsync =
              ref.watch(elijahFamilyDetailsStreamProvider(familyId));
          return familyAsync.when(
            loading: () => const Scaffold(
              bottomNavigationBar: AppBottomNavigation(currentIndex: 3),
              body: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stack) => Scaffold(
              appBar: const DashboardHeader(),
              bottomNavigationBar: const AppBottomNavigation(currentIndex: 3),
              body: Center(
                child: Text('Failed to load Elijah Family: $error'),
              ),
            ),
            data: (family) {
              if (family == null) {
                return Scaffold(
                  appBar: const DashboardHeader(),
                  bottomNavigationBar:
                      const AppBottomNavigation(currentIndex: 3),
                  body: const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'You are not a member of an Elijah Family yet.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                );
              }

              return StudentFamilyCommunityScreen(
                familyId: familyId,
                familyName: family.familyName,
              );
            },
          );
        }
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Scaffold(
        body: Center(child: Text('Error loading profile: $err')),
      ),
    );
  }
}
