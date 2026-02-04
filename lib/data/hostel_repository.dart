import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'models.dart';

class HostelRepository extends ChangeNotifier {
  static const _kRooms = 'hostel_rooms';
  static const _kStudents = 'hostel_students';
  static const _kAllocations = 'hostel_allocations';
  static const _kAdminLoggedIn = 'admin_logged_in';

  SharedPreferences? _prefs;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final List<HostelRoom> _rooms = [];
  final List<Student> _students = [];
  final List<Allocation> _allocations = [];

  bool _adminLoggedIn = false;

  List<HostelRoom> get rooms => List.unmodifiable(_rooms);
  List<Student> get students => List.unmodifiable(_students);
  List<Allocation> get allocations => List.unmodifiable(_allocations);
  bool get adminLoggedIn => _adminLoggedIn;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _adminLoggedIn = _prefs?.getBool(_kAdminLoggedIn) ?? false;

    _rooms
      ..clear()
      ..addAll(_loadRooms());
    _students
      ..clear()
      ..addAll(_loadStudents());
    _allocations
      ..clear()
      ..addAll(_loadAllocations());

    notifyListeners();
  }

  // ---------- Dashboard helpers ----------

  int occupancyForRoom(String roomId) {
    return _allocations.where((a) => a.roomId == roomId).length;
  }

  Allocation? allocationForStudent(String studentId) {
    for (final a in _allocations) {
      if (a.studentId == studentId) return a;
    }
    return null;
  }

  HostelRoom? roomById(String roomId) {
    for (final r in _rooms) {
      if (r.id == roomId) return r;
    }
    return null;
  }

  Student? studentById(String studentId) {
    for (final s in _students) {
      if (s.id == studentId) return s;
    }
    return null;
  }

  bool roomHasSpace(String roomId) {
    final room = roomById(roomId);
    if (room == null) return false;
    if (!room.isEnabled) return false;
    return occupancyForRoom(roomId) < room.capacity;
  }

  int get totalRooms => _rooms.length;
  int get totalStudents => _students.length;

  int get availableRooms {
    return _rooms
        .where((r) => r.isEnabled && occupancyForRoom(r.id) < r.capacity)
        .length;
  }

  int get occupiedRooms {
    return _rooms.where((r) => occupancyForRoom(r.id) > 0).length;
  }

  // ---------- Auth ----------

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    try {
      // Treat username as email for Firebase Auth
      String email = username.trim();
      // If username doesn't contain @, append a default domain
      if (!email.contains('@')) {
        email = '$email@admin.hostel.local';
      }
      
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (userCredential.user != null) {
        _adminLoggedIn = true;
        await _prefs?.setBool(_kAdminLoggedIn, true);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Login error: $e');
      return false;
    }
  }

  Future<bool> register({
    required String username,
    required String password,
  }) async {
    try {
      String email = username.trim();
      if (!email.contains('@')) {
        email = '$email@admin.hostel.local';
      }

      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        _adminLoggedIn = true;
        await _prefs?.setBool(_kAdminLoggedIn, true);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Registration error: $e');
      rethrow; // Rethrow to show error message in UI if needed
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    _adminLoggedIn = false;
    await _prefs?.setBool(_kAdminLoggedIn, false);
    notifyListeners();
  }

  // ---------- Room CRUD ----------

  Future<void> addRoom({
    required String roomNumber,
    required int capacity,
    required String blockName,
    required bool isEnabled,
  }) async {
    final normalized = roomNumber.trim();
    if (normalized.isEmpty) {
      throw const FormatException('Room number is required.');
    }
    if (_rooms.any(
      (r) => r.roomNumber.toLowerCase() == normalized.toLowerCase(),
    )) {
      throw const FormatException('Room number already exists.');
    }
    if (capacity <= 0) {
      throw const FormatException('Capacity must be at least 1.');
    }

    _rooms.add(
      HostelRoom(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        roomNumber: normalized,
        capacity: capacity,
        blockName: blockName.trim(),
        isEnabled: isEnabled,
      ),
    );
    await _saveAll();
  }

  Future<void> updateRoom(HostelRoom updated) async {
    final idx = _rooms.indexWhere((r) => r.id == updated.id);
    if (idx == -1) return;

    final normalized = updated.roomNumber.trim();
    if (normalized.isEmpty) {
      throw const FormatException('Room number is required.');
    }
    if (_rooms.any(
      (r) =>
          r.id != updated.id &&
          r.roomNumber.toLowerCase() == normalized.toLowerCase(),
    )) {
      throw const FormatException('Room number already exists.');
    }
    if (updated.capacity <= 0) {
      throw const FormatException('Capacity must be at least 1.');
    }
    if (occupancyForRoom(updated.id) > updated.capacity) {
      throw const FormatException('Capacity is less than current occupancy.');
    }

    _rooms[idx] = updated.copyWith(
      roomNumber: normalized,
      blockName: updated.blockName.trim(),
    );
    await _saveAll();
  }

  Future<void> deleteRoom(String roomId) async {
    _rooms.removeWhere((r) => r.id == roomId);
    _allocations.removeWhere((a) => a.roomId == roomId);
    await _saveAll();
  }

  // ---------- Student CRUD ----------

  Future<void> addStudent({
    required String rollNo,
    required String name,
    required String department,
    required String year,
    required String phone,
  }) async {
    final rn = rollNo.trim();
    if (rn.isEmpty) throw const FormatException('Roll number is required.');
    if (_students.any((s) => s.rollNo.toLowerCase() == rn.toLowerCase())) {
      throw const FormatException('Roll number already exists.');
    }
    if (name.trim().isEmpty) {
      throw const FormatException('Student name is required.');
    }

    _students.add(
      Student(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        rollNo: rn,
        name: name.trim(),
        department: department.trim(),
        year: year.trim(),
        phone: phone.trim(),
      ),
    );
    await _saveAll();
  }

  Future<void> updateStudent(Student updated) async {
    final idx = _students.indexWhere((s) => s.id == updated.id);
    if (idx == -1) return;

    final rn = updated.rollNo.trim();
    if (rn.isEmpty) throw const FormatException('Roll number is required.');
    if (_students.any(
      (s) => s.id != updated.id && s.rollNo.toLowerCase() == rn.toLowerCase(),
    )) {
      throw const FormatException('Roll number already exists.');
    }
    if (updated.name.trim().isEmpty) {
      throw const FormatException('Student name is required.');
    }

    _students[idx] = updated.copyWith(
      rollNo: rn,
      name: updated.name.trim(),
      department: updated.department.trim(),
      year: updated.year.trim(),
      phone: updated.phone.trim(),
    );
    await _saveAll();
  }

  Future<void> deleteStudent(String studentId) async {
    _students.removeWhere((s) => s.id == studentId);
    _allocations.removeWhere((a) => a.studentId == studentId);
    await _saveAll();
  }

  // ---------- Allocation ----------

  Future<void> allocateRoom({
    required String studentId,
    required String roomId,
  }) async {
    if (studentById(studentId) == null) {
      throw const FormatException('Student not found.');
    }
    final room = roomById(roomId);
    if (room == null) {
      throw const FormatException('Room not found.');
    }
    if (!room.isEnabled) {
      throw const FormatException('Room is not available.');
    }
    if (allocationForStudent(studentId) != null) {
      throw const FormatException('Student is already allocated.');
    }
    if (!roomHasSpace(roomId)) {
      throw const FormatException('Room is full.');
    }

    _allocations.add(
      Allocation(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        studentId: studentId,
        roomId: roomId,
        allocatedAtIso: DateTime.now().toIso8601String(),
      ),
    );
    await _saveAll();
  }

  Future<void> deallocate(String allocationId) async {
    _allocations.removeWhere((a) => a.id == allocationId);
    await _saveAll();
  }

  // ---------- Persistence ----------

  List<HostelRoom> _loadRooms() {
    final raw = _prefs?.getString(_kRooms);
    if (raw == null || raw.trim().isEmpty) return const [];
    return decodeJsonList(raw).map(HostelRoom.fromJson).toList();
  }

  List<Student> _loadStudents() {
    final raw = _prefs?.getString(_kStudents);
    if (raw == null || raw.trim().isEmpty) return const [];
    return decodeJsonList(raw).map(Student.fromJson).toList();
  }

  List<Allocation> _loadAllocations() {
    final raw = _prefs?.getString(_kAllocations);
    if (raw == null || raw.trim().isEmpty) return const [];
    return decodeJsonList(raw).map(Allocation.fromJson).toList();
  }

  Future<void> _saveAll() async {
    await _prefs?.setString(
      _kRooms,
      encodeListToJson(_rooms, (r) => r.toJson()),
    );
    await _prefs?.setString(
      _kStudents,
      encodeListToJson(_students, (s) => s.toJson()),
    );
    await _prefs?.setString(
      _kAllocations,
      encodeListToJson(_allocations, (a) => a.toJson()),
    );
    notifyListeners();
  }
}
