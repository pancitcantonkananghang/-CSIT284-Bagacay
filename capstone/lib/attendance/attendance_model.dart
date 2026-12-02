class Student {
  final String id;
  final String name;

  const Student({required this.id, required this.name});
}

class AttendanceRecord {
  final String studentId;
  final String name;
  final DateTime time;

  const AttendanceRecord({
    required this.studentId,
    required this.name,
    required this.time,
  });
}

enum MarkResult { success, alreadyMarked, invalidSession, error }
