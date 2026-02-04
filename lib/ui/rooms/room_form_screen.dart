import 'package:flutter/material.dart';

import '../../data/hostel_repository.dart';
import '../../data/models.dart';

class RoomFormScreen extends StatefulWidget {
  const RoomFormScreen({super.key, required this.repo, this.room});

  final HostelRepository repo;
  final HostelRoom? room;

  @override
  State<RoomFormScreen> createState() => _RoomFormScreenState();
}

class _RoomFormScreenState extends State<RoomFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _roomNumber;
  late final TextEditingController _capacity;
  late final TextEditingController _blockName;
  bool _enabled = true;
  bool _saving = false;

  bool get _isEdit => widget.room != null;

  @override
  void initState() {
    super.initState();
    final room = widget.room;
    _roomNumber = TextEditingController(text: room?.roomNumber ?? '');
    _capacity = TextEditingController(text: room?.capacity.toString() ?? '');
    _blockName = TextEditingController(text: room?.blockName ?? '');
    _enabled = room?.isEnabled ?? true;
  }

  @override
  void dispose() {
    _roomNumber.dispose();
    _capacity.dispose();
    _blockName.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final cap = int.tryParse(_capacity.text.trim()) ?? 0;

    setState(() => _saving = true);
    try {
      if (_isEdit) {
        final room = widget.room!;
        await widget.repo.updateRoom(
          room.copyWith(
            roomNumber: _roomNumber.text,
            capacity: cap,
            blockName: _blockName.text,
            isEnabled: _enabled,
          ),
        );
      } else {
        await widget.repo.addRoom(
          roomNumber: _roomNumber.text,
          capacity: cap,
          blockName: _blockName.text,
          isEnabled: _enabled,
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
    final title = _isEdit ? 'Edit Room' : 'Add Room';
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
                      controller: _roomNumber,
                      decoration: const InputDecoration(
                        labelText: 'Room Number',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter room number'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _capacity,
                      decoration: const InputDecoration(
                        labelText: 'Capacity',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        if (n == null || n <= 0) return 'Enter valid capacity';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _blockName,
                      decoration: const InputDecoration(
                        labelText: 'Block Name (e.g., A, B)',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Available for allocation'),
                      subtitle: Text(_enabled ? 'Yes' : 'No'),
                      value: _enabled,
                      onChanged: (v) => setState(() => _enabled = v),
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
                            : Text(_isEdit ? 'Save Changes' : 'Add Room'),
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
