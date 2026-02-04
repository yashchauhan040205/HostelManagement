import 'package:flutter/material.dart';

import '../../data/hostel_repository.dart';
import '../../data/models.dart';

class AllocationsScreen extends StatelessWidget {
  const AllocationsScreen({super.key, required this.repo, this.showAppBar = true});

  final HostelRepository repo;
  final bool showAppBar;

  Future<void> _confirmRemove(
    BuildContext context,
    Allocation allocation,
    String label,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove allocation?'),
        content: Text('Remove room allocation for $label ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await repo.deallocate(allocation.id);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: repo,
      builder: (context, _) {
        final list = repo.allocations.toList()
          ..sort(
            (a, b) =>
                a.allocatedAt?.compareTo(b.allocatedAt ?? DateTime(1970)) ?? 0,
          );

        return Scaffold(
          appBar: showAppBar ? AppBar(title: const Text('Allocated Rooms')) : null,
          body: list.isEmpty
              ? const _EmptyState(
                  title: 'No allocations yet',
                  subtitle:
                      'Allocate rooms to students from the "Allocate Room" screen.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final a = list[i];
                    final student = repo.studentById(a.studentId);
                    final room = repo.roomById(a.roomId);
                    final dt = a.allocatedAt;
                    final when = dt == null
                        ? ''
                        : '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
                    final label = student == null
                        ? 'Unknown student'
                        : '${student.name} (${student.rollNo})';
                    final roomLabel = room == null
                        ? 'Unknown room'
                        : 'Room ${room.roomNumber} (Block ${room.blockName.isEmpty ? "-" : room.blockName})';

                    return Card(
                      elevation: 0,
                      child: ListTile(
                        leading: const Icon(Icons.meeting_room_outlined),
                        title: Text(
                          label,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text('$roomLabel\nAllocated: $when'),
                        isThreeLine: true,
                        trailing: IconButton(
                          tooltip: 'Remove allocation',
                          onPressed: () => _confirmRemove(context, a, label),
                          icon: const Icon(Icons.close),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.assignment_outlined, size: 54),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(subtitle, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
