import 'package:flutter/material.dart';

import '../../data/hostel_repository.dart';
import '../../data/models.dart';
import 'student_form_screen.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key, required this.repo, this.showAppBar = true});

  final HostelRepository repo;
  final bool showAppBar;

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  String _query = '';

  HostelRepository get repo => widget.repo;

  Future<void> _confirmDelete(BuildContext context, Student student) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete student?'),
        content: Text(
          '${student.name} (${student.rollNo}) will be removed.\nAny allocation for this student will be cleared.',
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
    await repo.deleteStudent(student.id);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: repo,
      builder: (context, _) {
        final all = repo.students;
        final q = _query.trim().toLowerCase();
        final students = q.isEmpty
            ? all
            : all.where((s) {
                final name = s.name.toLowerCase();
                final roll = s.rollNo.toLowerCase();
                final dept = s.department.toLowerCase();
                return name.contains(q) || roll.contains(q) || dept.contains(q);
              }).toList();
        return Scaffold(
          appBar: widget.showAppBar
              ? AppBar(title: const Text('Manage Students'))
              : null,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => StudentFormScreen(repo: repo)),
            ),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add Student'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Search by name / roll no / department...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 12),
              if (all.isEmpty)
                const _EmptyState(
                  title: 'No students yet',
                  subtitle: 'Tap "Add Student" to create student records.',
                )
              else if (students.isEmpty)
                const _EmptyState(
                  title: 'No matching students',
                  subtitle: 'Try a different search term.',
                )
              else
                ...List.generate(students.length, (i) {
                  final s = students[i];
                  final alloc = repo.allocationForStudent(s.id);
                  final room = alloc == null ? null : repo.roomById(alloc.roomId);
                  final allocatedText = room == null
                      ? 'Not allocated'
                      : 'Allocated: Room ${room.roomNumber} (Block ${room.blockName.isEmpty ? '-' : room.blockName})';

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
                            s.rollNo.length <= 3 ? s.rollNo : s.rollNo.substring(0, 3),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        title: Text(
                          s.name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  _InfoChip(
                                    icon: Icons.badge_outlined,
                                    label: 'Roll ${s.rollNo}',
                                  ),
                                  _InfoChip(
                                    icon: Icons.school_outlined,
                                    label: s.department.isEmpty ? '-' : s.department,
                                  ),
                                  _InfoChip(
                                    icon: Icons.calendar_month_outlined,
                                    label: s.year.isEmpty ? '-' : s.year,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(allocatedText),
                            ],
                          ),
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'edit') {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => StudentFormScreen(repo: repo, student: s),
                                ),
                              );
                            } else if (value == 'delete') {
                              await _confirmDelete(context, s);
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(value: 'delete', child: Text('Delete')),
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
            const Icon(Icons.people_outline, size: 54),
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
