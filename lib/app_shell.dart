import 'package:flutter/material.dart';
import '../../core/widgets/custom_bottom_nav.dart';
import '../features/home/home_screen.dart';
import '../features/search/search_screen.dart';
import '../features/guide/guide_screen.dart';
import '../features/profile/profile_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    // Standard default search parameters (center around Chennai / IIT Madras coordinates)
    const SearchScreen(category: 'all', lat: 12.9915, lng: 80.2336),
    const GuideScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
