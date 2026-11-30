import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/common/widgets/upcoming_events_carousel.dart';
import 'package:indiscipleship/features/dashboard/presentation/widgets/app_drawer.dart';

// import 'package:indiscipleship/features/dashboard/presentation/widgets/app_drawer.dart';
import 'package:indiscipleship/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:indiscipleship/features/dashboard/presentation/widgets/welcome_card.dart';

import 'package:indiscipleship/features/dashboard/presentation/widgets/progress_card.dart';
import '../../../../common/widgets/app_bottom_navigation.dart';

class WithoutMentorDashboardScreen extends ConsumerWidget {
  const WithoutMentorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const DashboardHeader(),
      drawer: const AppDrawer(currentRoute: '/wm-dashboard'),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const WelcomeCard(),
                 Padding(
                   padding: const EdgeInsets.all(24.0),
                   child: const UpcomingEventsCarousel(),
                 ),
              const SizedBox(height: 24),
              // const JourneyCard(),
              const ProgressCard(),
              const SizedBox(height: 32), // Bottom padding
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 0),
    );
  }
}
