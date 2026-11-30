import 'package:flutter/material.dart';
import '../../../../common/widgets/app_bottom_navigation.dart';
import '../../../dashboard/presentation/widgets/app_drawer.dart';
import '../../../dashboard/presentation/widgets/dashboard_header.dart';
import '../widgets/profile_card.dart';
import '../widgets/journey_level_card.dart';
import '../widgets/preferences_card.dart';
import '../widgets/account_card.dart';
import '../widgets/help_support_card.dart';
import '../widgets/logout_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DashboardHeader(),
      drawer: const AppDrawer(currentRoute: '/profile'),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: const [
              SizedBox(height: 24),
              ProfileCard(),
              JourneyLevelCard(),
              PreferencesCard(),
              AccountCard(),
              HelpSupportCard(),
              SizedBox(height: 24),
              LogoutButton(),
              SizedBox(height: 32),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 4),
    );
  }
}
