import 'package:flutter/material.dart';

import '../data/hostel_repository.dart';
import 'widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.repo, this.showAppBar = true});

  final HostelRepository repo;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: repo,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        return Scaffold(
          appBar: showAppBar ? AppBar(title: const Text('Dashboard')) : null,
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Overview',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final twoCol = constraints.maxWidth >= 520;
                  return GridView.count(
                    crossAxisCount: twoCol ? 2 : 1,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: twoCol ? 2.9 : 3.2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      StatCard(
                        title: 'Total Rooms',
                        value: repo.totalRooms.toString(),
                        icon: Icons.apartment_outlined,
                        color: Colors.indigo,
                      ),
                      StatCard(
                        title: 'Available Rooms',
                        value: repo.availableRooms.toString(),
                        icon: Icons.event_available_outlined,
                        color: Colors.green,
                      ),
                      StatCard(
                        title: 'Occupied Rooms',
                        value: repo.occupiedRooms.toString(),
                        icon: Icons.meeting_room_outlined,
                        color: Colors.orange,
                      ),
                      StatCard(
                        title: 'Total Students',
                        value: repo.totalStudents.toString(),
                        icon: Icons.people_outline,
                        color: Colors.blue,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 0,
                color: scheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.lightbulb_outline, color: scheme.onPrimaryContainer),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Tip: Add rooms and students first, then allocate rooms.\nAllocation will not exceed room capacity.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
