import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/common/widgets/upcoming_events_carousel.dart';
import '../widgets/app_drawer.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/welcome_card.dart';
// import '../widgets/journey_card.dart';
import '../widgets/progress_card.dart';

import '../../../../common/widgets/app_bottom_navigation.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const DashboardHeader(),
      drawer: const AppDrawer(currentRoute: '/dashboard'),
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
