import 'dart:convert';

class HostelRoom {
  HostelRoom({
    required this.id,
    required this.roomNumber,
    required this.capacity,
    required this.blockName,
    required this.isEnabled,
  });

  final String id;
  final String roomNumber;
  final int capacity;
  final String blockName;
  final bool isEnabled;

  HostelRoom copyWith({
    String? roomNumber,
    int? capacity,
    String? blockName,
    bool? isEnabled,
  }) {
    return HostelRoom(
      id: id,
      roomNumber: roomNumber ?? this.roomNumber,
      capacity: capacity ?? this.capacity,
      blockName: blockName ?? this.blockName,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'roomNumber': roomNumber,
    'capacity': capacity,
    'blockName': blockName,
    'isEnabled': isEnabled,
  };

  static HostelRoom fromJson(Map<String, dynamic> json) {
    return HostelRoom(
      id: json['id'] as String,
      roomNumber: json['roomNumber'] as String,
      capacity: (json['capacity'] as num).toInt(),
      blockName: json['blockName'] as String,
      isEnabled: json['isEnabled'] as bool? ?? true,
    );
  }
}

class Student {
  Student({
    required this.id,
    required this.rollNo,
    required this.name,
    required this.department,
    required this.year,
    required this.phone,
  });

  final String id;
  final String rollNo;
  final String name;
  final String department;
  final String year;
  final String phone;

  Student copyWith({
    String? rollNo,
    String? name,
    String? department,
    String? year,
    String? phone,
  }) {
    return Student(
      id: id,
      rollNo: rollNo ?? this.rollNo,
      name: name ?? this.name,
      department: department ?? this.department,
      year: year ?? this.year,
      phone: phone ?? this.phone,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'rollNo': rollNo,
    'name': name,
    'department': department,
    'year': year,
    'phone': phone,
  };

  static Student fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] as String,
      rollNo: json['rollNo'] as String,
      name: json['name'] as String,
      department: json['department'] as String,
      year: json['year'] as String,
      phone: json['phone'] as String? ?? '',
    );
  }
}

class Allocation {
  Allocation({
    required this.id,
    required this.studentId,
    required this.roomId,
    required this.allocatedAtIso,
  });

  final String id;
  final String studentId;
  final String roomId;
  final String allocatedAtIso;

  DateTime? get allocatedAt {
    try {
      return DateTime.parse(allocatedAtIso);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'studentId': studentId,
    'roomId': roomId,
    'allocatedAtIso': allocatedAtIso,
  };

  static Allocation fromJson(Map<String, dynamic> json) {
    return Allocation(
      id: json['id'] as String,
      studentId: json['studentId'] as String,
      roomId: json['roomId'] as String,
      allocatedAtIso: json['allocatedAtIso'] as String,
    );
  }
}

String encodeListToJson<T>(
  List<T> items,
  Map<String, dynamic> Function(T) toJson,
) {
  return jsonEncode(items.map(toJson).toList());
}

List<Map<String, dynamic>> decodeJsonList(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! List) return const [];
  return decoded
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();
}
