import 'package:book_app/screens/dashboard.dart';
import 'package:book_app/screens/profile.dart';
import 'package:book_app/screens/stats.dart';
import 'package:book_app/widgets/searchanchorbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NavigationScreen extends ConsumerStatefulWidget {
  const NavigationScreen({super.key});

  @override
  ConsumerState<NavigationScreen> createState() {
    return _NavigationScreenState();
  }
}

class _NavigationScreenState extends ConsumerState<NavigationScreen> {
  int _selectedPageIndex = 0;

  void _selectPage(int index) {
    setState(() {
      _selectedPageIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget activePage = DashboardScreen();

    if (_selectedPageIndex == 1) {
      activePage = StatsScreen();
    }
    if (_selectedPageIndex == 2) {
      activePage = ProfileScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Bubo',
          style: Theme.of(context).textTheme.displaySmall!.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.6,
              child: SearchAnchorBar(),
            ),
          ),
        ],
      ),
      body: activePage,
      bottomNavigationBar: BottomNavigationBar(
        onTap: _selectPage,
        currentIndex: _selectedPageIndex,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Stats'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
