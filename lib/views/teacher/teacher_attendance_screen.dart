import 'package:flutter/material.dart';
import '../../data/models/session_model.dart';

class TeacherAttendanceScreen extends StatefulWidget {
  final List<TuitionSessionModel> initialSessions;

  const TeacherAttendanceScreen({
    super.key,
    this.initialSessions = const [],
  });

  @override
  State<TeacherAttendanceScreen> createState() => _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  late List<TuitionSessionModel> _sessions;

  @override
  void initState() {
    super.initState();
    _sessions = List<TuitionSessionModel>.from(widget.initialSessions);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Manual Attendance Marking (P / A / L)',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'Joining Google Meet does not auto-mark attendance. Mark manually below.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        ..._sessions.asMap().entries.map((entry) {
          final index = entry.key;
          final session = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${session.studentName} • ${session.subject}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<AttendanceStatus>(
                    segments: const [
                      ButtonSegment(value: AttendanceStatus.present, label: Text('Present')),
                      ButtonSegment(value: AttendanceStatus.absent, label: Text('Absent')),
                      ButtonSegment(value: AttendanceStatus.late, label: Text('Late')),
                    ],
                    selected: {
                      session.attendanceStatus == AttendanceStatus.pending
                          ? AttendanceStatus.present
                          : session.attendanceStatus,
                    },
                    onSelectionChanged: (newSelection) {
                      setState(() {
                        _sessions[index] = TuitionSessionModel(
                          id: session.id,
                          studentId: session.studentId,
                          studentName: session.studentName,
                          teacherId: session.teacherId,
                          teacherName: session.teacherName,
                          subject: session.subject,
                          startTime: session.startTime,
                          endTime: session.endTime,
                          meetLink: session.meetLink,
                          attendanceStatus: newSelection.first,
                          topicTaught: session.topicTaught,
                          dailyRemark: session.dailyRemark,
                          sharedGroupKey: session.sharedGroupKey,
                        );
                      });
                    },
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}