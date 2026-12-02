import '../models/attendance_model.dart';

// Hardcoded roster: one class/section only.
const List<Student> roster = [
  Student(id: '2024-001', name: 'Juan Dela Cruz'),
  Student(id: '2024-002', name: 'Maria Santos'),
  Student(id: '2024-003', name: 'Pedro Reyes'),
  Student(id: '2024-004', name: 'Ana Lopez'),
  Student(id: '2024-005', name: 'Jose Garcia'),
];

Student? findStudent(String id) {
  for (final s in roster) {
    if (s.id == id.trim()) return s;
  }
  return null;
}
