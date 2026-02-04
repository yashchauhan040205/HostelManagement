import 'package:flutter/material.dart';

import '../../data/hostel_repository.dart';
import '../../data/models.dart';

class AllocateRoomScreen extends StatefulWidget {
  const AllocateRoomScreen({super.key, required this.repo});

  final HostelRepository repo;

  @override
  State<AllocateRoomScreen> createState() => _AllocateRoomScreenState();
}

class _AllocateRoomScreenState extends State<AllocateRoomScreen> {
  Student? _selectedStudent;
  HostelRoom? _selectedRoom;
  bool _saving = false;

  HostelRepository get repo => widget.repo;

  Future<void> _allocate() async {
    if (_selectedStudent == null || _selectedRoom == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Select student and room.')));
      return;
    }

    setState(() => _saving = true);
    try {
      await repo.allocateRoom(
        studentId: _selectedStudent!.id,
        roomId: _selectedRoom!.id,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room allocated successfully.')),
      );
    } on FormatException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: repo,
      builder: (context, _) {
        final studentsWithoutRoom =
            repo.students
                .where((s) => repo.allocationForStudent(s.id) == null)
                .toList()
              ..sort((a, b) => a.rollNo.compareTo(b.rollNo));
        final availableRooms =
            repo.rooms.where((r) => repo.roomHasSpace(r.id)).toList()
              ..sort((a, b) => a.roomNumber.compareTo(b.roomNumber));

        return Scaffold(
          appBar: AppBar(title: const Text('Allocate Room')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Select Student',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<Student>(
                        initialValue:
                            _selectedStudent != null &&
                                studentsWithoutRoom.contains(_selectedStudent)
                            ? _selectedStudent
                            : null,
                        items: studentsWithoutRoom
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text('${s.rollNo} - ${s.name}'),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _selectedStudent = v),
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Choose a student',
                        ),
                      ),
                      if (studentsWithoutRoom.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'All students are already allocated or no students added.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Select Room',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<HostelRoom>(
                        initialValue:
                            _selectedRoom != null &&
                                availableRooms.contains(_selectedRoom)
                            ? _selectedRoom
                            : null,
                        items: availableRooms
                            .map(
                              (r) => DropdownMenuItem(
                                value: r,
                                child: Text(
                                  'Room ${r.roomNumber} (Block ${r.blockName.isEmpty ? "-" : r.blockName}) - '
                                  'Capacity ${r.capacity}, Occupied ${repo.occupancyForRoom(r.id)}',
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _selectedRoom = v),
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Choose an available room',
                        ),
                      ),
                      if (availableRooms.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'No rooms with free capacity. Add rooms or increase capacity.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _saving ? null : _allocate,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: const Text('Allocate Room'),
              ),
            ],
          ),
        );
      },
    );
  }
}
