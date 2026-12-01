import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dashboard_page.dart';
import 'calculator_screen.dart';
import 'profile_page.dart';
import 'social_media/social_media.dart';

// MainScreen is the home screen after successful login.
// It holds a bottom navigation bar with four tabs:
// Dashboard, Calculator, Social, and Profile.
class MainScreen extends StatefulWidget {
  // The currently signed-in Firebase user.
  final User user;

  const MainScreen({
    super.key,
    required this.user,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Currently selected tab index (0 = Dashboard, 1 = Calculator, etc.)
  int selectedIndex = 0;
  // The four pages, built once in initState.
  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();
    // Use the user's email as the account label; fall back to UID if no email.
    final accountLabel = widget.user.email ?? widget.user.uid;
    pages = [
      DashboardPage(username: accountLabel),
      const CalculatorScreen(),
      SocialMediaPage(username: accountLabel),
      ProfilePage(user: widget.user),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps all pages mounted so their state is preserved.
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.calculate),
            label: 'Calculator',
          ),
          NavigationDestination(
            icon: Icon(Icons.people),
            label: 'Social',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
