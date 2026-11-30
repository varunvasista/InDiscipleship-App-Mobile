import 'package:flutter/material.dart';

import 'package:indiscipleship/features/mentor/presentation/widgets/mentor_dashboard_header.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../common/widgets/app_bottom_navigation.dart';
import '../../../dashboard/presentation/widgets/app_drawer.dart';
import '../../../profile/presentation/widgets/logout_button.dart';
import '../widgets/mentor_profile_card.dart';
import '../widgets/mentor_journey_summary_card.dart';

import '../widgets/mentor_role_card.dart';
import '../widgets/mentor_settings_card.dart';

class MentorDashboardProfileScreen extends ConsumerWidget {
  const MentorDashboardProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const MentorDashboardHeader(showDrawer: true),
      drawer: const AppDrawer(currentRoute: '/mentor-profile'),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 4),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: const [
              SizedBox(height: 24),
              MentorProfileCard(),
              MentorJourneySummaryCard(),
              MentorRoleCard(),
              MentorSettingsCard(),
              SizedBox(height: 24),
              LogoutButton(),
              SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
