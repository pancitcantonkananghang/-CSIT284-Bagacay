import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_model.dart';

/// Firestore layout:
///   sessions/{sessionId}                 -> { startedAt }
///   sessions/{sessionId}/present/{id}    -> { name, time }
class AttendanceService {
  static final _db = FirebaseFirestore.instance;

  static Future<String> createSession() async {
    const chars = 'abcdefghjkmnpqrstuvwxyz23456789';
    final rnd = Random.secure();
    final id = List.generate(6, (_) => chars[rnd.nextInt(chars.length)]).join();
    await _db
        .collection('sessions')
        .doc(id)
        .set({'startedAt': FieldValue.serverTimestamp()});
    return id;
  }

  static Stream<List<AttendanceRecord>> watchPresent(String sessionId) {
    return _db
        .collection('sessions')
        .doc(sessionId)
        .collection('present')
        .snapshots()
        .map((snap) => snap.docs.map((d) {
              final data = d.data();
              return AttendanceRecord(
                studentId: d.id,
                name: data['name'] as String? ?? '',
                time: (data['time'] as Timestamp?)?.toDate() ?? DateTime.now(),
              );
            }).toList());
  }

  static Future<MarkResult> markPresent(String sessionId, Student student) async {
    final session = await _db.collection('sessions').doc(sessionId).get();
    if (!session.exists) return MarkResult.invalidSession;

    final ref = session.reference.collection('present').doc(student.id);
    if ((await ref.get()).exists) return MarkResult.alreadyMarked;

    await ref.set({
      'name': student.name,
      'time': FieldValue.serverTimestamp(),
    });
    return MarkResult.success;
  }
}
