import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../data/roster_data.dart';
import '../models/attendance_model.dart';
import '../attendance/attendance_service.dart';
import '../attendance/attendance_tile.dart';

class TeacherScreen extends StatefulWidget {
  const TeacherScreen({Key? key}) : super(key: key);

  @override
  State<TeacherScreen> createState() => _TeacherScreenState();
}

class _TeacherScreenState extends State<TeacherScreen> {
  String? _sessionId;
  bool _loading = false;

  Future<void> _startSession() async {
    setState(() => _loading = true);
    try {
      final id = await AttendanceService.createSession();
      if (mounted) setState(() => _sessionId = id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start session: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildStart() {
    return Center(
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        icon: _loading
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.play_arrow_rounded),
        label: const Text('Start Class Session', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        onPressed: _loading ? null : _startSession,
      ),
    );
  }

  Widget _buildSession() {
    return Column(
      children: [
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                QrImageView(data: _sessionId!, size: 200, backgroundColor: Colors.white),
                const SizedBox(height: 8),
                Text('Session code: $_sessionId',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: StreamBuilder<List<AttendanceRecord>>(
            stream: AttendanceService.watchPresent(_sessionId!),
            builder: (context, snapshot) {
              final records = {
                for (final r in snapshot.data ?? <AttendanceRecord>[]) r.studentId: r
              };
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Present: ${records.length} / ${roster.length}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView(
                      children: roster
                          .map((s) => AttendanceTile(
                                name: s.name,
                                studentId: s.id,
                                time: records[s.id]?.time,
                              ))
                          .toList(),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Teacher')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _sessionId == null ? _buildStart() : _buildSession(),
        ),
      ),
    );
  }
}
