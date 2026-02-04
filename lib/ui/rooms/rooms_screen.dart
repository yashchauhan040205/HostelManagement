import 'package:flutter/material.dart';

import '../../data/hostel_repository.dart';
import '../../data/models.dart';
import 'room_form_screen.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key, required this.repo, this.showAppBar = true});

  final HostelRepository repo;
  final bool showAppBar;

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  String _query = '';

  HostelRepository get repo => widget.repo;

  Future<void> _confirmDelete(BuildContext context, HostelRoom room) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete room?'),
        content: Text(
          'Room ${room.roomNumber} will be removed.\nAllocated students in this room will be unassigned.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await repo.deleteRoom(room.id);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: repo,
      builder: (context, _) {
        final roomsAll = repo.rooms;
        final q = _query.trim().toLowerCase();
        final rooms = q.isEmpty
            ? roomsAll
            : roomsAll.where((r) {
                final block = r.blockName.toLowerCase();
                final rn = r.roomNumber.toLowerCase();
                return rn.contains(q) || block.contains(q);
              }).toList();
        return Scaffold(
          appBar:
              widget.showAppBar ? AppBar(title: const Text('Manage Rooms')) : null,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => RoomFormScreen(repo: repo)),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Add Room'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Search by room number or block...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 12),
              if (roomsAll.isEmpty)
                const _EmptyState(
                  title: 'No rooms yet',
                  subtitle: 'Tap "Add Room" to create hostel rooms.',
                )
              else if (rooms.isEmpty)
                const _EmptyState(
                  title: 'No matching rooms',
                  subtitle: 'Try a different search term.',
                )
              else
                ...List.generate(rooms.length, (i) {
                  final room = rooms[i];
                  final occ = repo.occupancyForRoom(room.id);
                  final canAllocate =
                      room.isEnabled && occ < room.capacity;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      elevation: 0,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: CircleAvatar(
                          child: Text(
                            room.roomNumber,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        title: Text(
                          'Room ${room.roomNumber}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _InfoChip(
                                icon: Icons.apartment_outlined,
                                label:
                                    'Block ${room.blockName.isEmpty ? '-' : room.blockName}',
                              ),
                              _InfoChip(
                                icon: Icons.people_outline,
                                label: 'Capacity ${room.capacity}',
                              ),
                              _InfoChip(
                                icon: Icons.event_seat_outlined,
                                label: 'Occupied $occ',
                              ),
                              _StatusChip(
                                available: canAllocate,
                                enabled: room.isEnabled,
                              ),
                            ],
                          ),
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'edit') {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => RoomFormScreen(
                                    repo: repo,
                                    room: room,
                                  ),
                                ),
                              );
                            } else if (value == 'toggle') {
                              await repo.updateRoom(
                                room.copyWith(isEnabled: !room.isEnabled),
                              );
                            } else if (value == 'delete') {
                              await _confirmDelete(context, room);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Text('Edit'),
                            ),
                            PopupMenuItem(
                              value: 'toggle',
                              child: Text(
                                room.isEnabled
                                    ? 'Mark Unavailable'
                                    : 'Mark Available',
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
      avatar: Icon(icon, size: 16),
      label: Text(label),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.available, required this.enabled});

  final bool available;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (text, color) = !enabled
        ? ('Unavailable', scheme.error)
        : available
            ? ('Available', Colors.green)
            : ('Full', Colors.orange);

    return Chip(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      label: Text(text),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w700),
      side: BorderSide(color: color.withValues(alpha: 0.3)),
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
            const Icon(Icons.meeting_room_outlined, size: 54),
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
