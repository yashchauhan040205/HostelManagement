import 'package:flutter/material.dart';

import '../data/hostel_repository.dart';
import 'allocations/allocate_room_screen.dart';
import 'allocations/allocations_screen.dart';
import 'dashboard_screen.dart';
import 'login_screen.dart';
import 'rooms/rooms_screen.dart';
import 'students/students_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repo});

  final HostelRepository repo;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  Future<void> _logout(BuildContext context) async {
    await widget.repo.logout();
    if (!context.mounted) return;
    await Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginScreen(repo: widget.repo)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = widget.repo;
    final pages = <Widget>[
      DashboardScreen(repo: repo, showAppBar: false),
      RoomsScreen(repo: repo, showAppBar: false),
      StudentsScreen(repo: repo, showAppBar: false),
      AllocateRoomScreen(repo: repo),
      AllocationsScreen(repo: repo, showAppBar: false),
    ];

    final titles = const [
      'Dashboard',
      'Rooms',
      'Students',
      'Allocate',
      'Allocated',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_index]),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.meeting_room_outlined),
            label: 'Rooms',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            label: 'Students',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            label: 'Allocate',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            label: 'Allocated',
          ),
        ],
      ),
    );
  }
}
