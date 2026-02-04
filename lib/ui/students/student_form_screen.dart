import 'package:flutter/material.dart';

import '../../data/hostel_repository.dart';
import '../../data/models.dart';

class StudentFormScreen extends StatefulWidget {
  const StudentFormScreen({super.key, required this.repo, this.student});

  final HostelRepository repo;
  final Student? student;

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _rollNo;
  late final TextEditingController _name;
  late final TextEditingController _department;
  late final TextEditingController _year;
  late final TextEditingController _phone;

  bool _saving = false;
  bool get _isEdit => widget.student != null;

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    _rollNo = TextEditingController(text: s?.rollNo ?? '');
    _name = TextEditingController(text: s?.name ?? '');
    _department = TextEditingController(text: s?.department ?? '');
    _year = TextEditingController(text: s?.year ?? '');
    _phone = TextEditingController(text: s?.phone ?? '');
  }

  @override
  void dispose() {
    _rollNo.dispose();
    _name.dispose();
    _department.dispose();
    _year.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      if (_isEdit) {
        final s = widget.student!;
        await widget.repo.updateStudent(
          s.copyWith(
            rollNo: _rollNo.text,
            name: _name.text,
            department: _department.text,
            year: _year.text,
            phone: _phone.text,
          ),
        );
      } else {
        await widget.repo.addStudent(
          rollNo: _rollNo.text,
          name: _name.text,
          department: _department.text,
          year: _year.text,
          phone: _phone.text,
        );
      }
      if (!mounted) return;
      Navigator.pop(context);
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
    final title = _isEdit ? 'Edit Student' : 'Add Student';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _rollNo,
                      decoration: const InputDecoration(
                        labelText: 'Roll Number',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter roll number'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(
                        labelText: 'Student Name',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter student name'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _department,
                      decoration: const InputDecoration(
                        labelText: 'Department',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _year,
                      decoration: const InputDecoration(
                        labelText: 'Year (e.g., 1st, 2nd)',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(_isEdit ? 'Save Changes' : 'Add Student'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
