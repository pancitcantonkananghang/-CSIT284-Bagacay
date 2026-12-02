import 'package:flutter/material.dart';
import '../data/roster_data.dart';
import '../models/attendance_model.dart';
import 'scanner_screen.dart';

class StudentScreen extends StatefulWidget {
  const StudentScreen({Key? key}) : super(key: key);

  @override
  State<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends State<StudentScreen> {
  final _idController = TextEditingController();
  String? _error;
  String? _message;
  bool _success = false;

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    final student = findStudent(_idController.text);
    if (student == null) {
      setState(() {
        _error = 'Student ID not found in this class.';
        _message = null;
      });
      return;
    }
    setState(() => _error = null);

    final result = await Navigator.push<MarkResult>(
      context,
      MaterialPageRoute(builder: (_) => ScannerScreen(student: student)),
    );
    if (result == null) return;

    setState(() {
      switch (result) {
        case MarkResult.success:
          _success = true;
          _message = 'Marked present: ${student.name}';
          break;
        case MarkResult.alreadyMarked:
          _success = true;
          _message = "You're already marked present.";
          break;
        case MarkResult.invalidSession:
          _success = false;
          _message = 'Invalid or expired QR code.';
          break;
        case MarkResult.error:
          _success = false;
          _message = 'Something went wrong. Check your connection.';
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Student')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _idController,
                decoration: InputDecoration(
                  labelText: 'Student ID',
                  hintText: 'e.g. 2024-001',
                  errorText: _error,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: const Text('Scan QR Code', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                onPressed: _scan,
              ),
              if (_message != null) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _success ? Colors.green.shade50 : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _success ? Icons.check_circle_rounded : Icons.error_rounded,
                        color: _success ? Colors.green.shade700 : Colors.red.shade700,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(_message!, style: const TextStyle(fontWeight: FontWeight.w600))),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
