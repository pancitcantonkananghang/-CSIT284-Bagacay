import 'package:flutter/material.dart';

class AttendanceTile extends StatelessWidget {
  final String name;
  final String studentId;
  final DateTime? time; // null = absent

  const AttendanceTile({
    Key? key,
    required this.name,
    required this.studentId,
    this.time,
  }) : super(key: key);

  String _fmt(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final present = time != null;
    final color = present ? Colors.green.shade700 : Colors.red.shade400;

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: Icon(
          present ? Icons.check_circle_rounded : Icons.cancel_rounded,
          color: color,
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(studentId),
        trailing: Text(
          present ? _fmt(time!) : 'Absent',
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
