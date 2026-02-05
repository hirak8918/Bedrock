import 'package:flutter/material.dart';
import '../../core/constants/strings.dart';
import '../../features/notes/presentation/screens/notes_list_screen.dart';
import '../../features/tasks/presentation/screens/tasks_screen.dart';
import '../../features/stats/presentation/screens/stats_screen.dart';

/// Bottom navigation shell for the app
///
/// Provides bottom navigation with exactly 3 tabs: Notes, Tasks, Stats
/// with settings accessible via app bar action.
class BottomNavShell extends StatefulWidget {
  const BottomNavShell({super.key});

  @override
  State<BottomNavShell> createState() => _BottomNavShellState();
}

class _BottomNavShellState extends State<BottomNavShell> {
  int _currentIndex = 0;
  int _previousIndex = 0;

  final List<Widget> _screens = const [
    NotesListScreen(),
    TasksScreen(),
    StatsScreen(),
  ];

  final List<NavigationDestination> _destinations = const [
    NavigationDestination(
      icon: Icon(Icons.note_outlined),
      selectedIcon: Icon(Icons.note),
      label: AppStrings.notesTab,
    ),
    NavigationDestination(
      icon: Icon(Icons.checklist_outlined),
      selectedIcon: Icon(Icons.checklist),
      label: AppStrings.tasksTab,
    ),
    NavigationDestination(
      icon: Icon(Icons.bar_chart_outlined),
      selectedIcon: Icon(Icons.bar_chart),
      label: AppStrings.statsTab,
    ),
  ];

  void _onDestinationSelected(int index) {
    if (index != _currentIndex) {
      setState(() {
        _previousIndex = _currentIndex;
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool slideRight = _currentIndex > _previousIndex;

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final offsetAnimation = Tween<Offset>(
            begin: Offset(slideRight ? 0.1 : -0.1, 0),
            end: Offset.zero,
          ).animate(animation);

          return SlideTransition(
            position: offsetAnimation,
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: _screens[_currentIndex],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: _destinations,
        animationDuration: const Duration(milliseconds: 400),
      ),
      floatingActionButton: null, // FABs are handled by individual screens
    );
  }
}

/// App shell with settings action in app bar
///
/// This widget wraps the bottom navigation and adds
/// a settings icon in the app bar.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return const BottomNavShell();
  }
}
