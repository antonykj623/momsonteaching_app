import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/session_model.dart';

class TeacherCalendarOption {
  final String id;
  final String name;
  final String gradeClass;

  const TeacherCalendarOption({
    required this.id,
    required this.name,
    required this.gradeClass,
  });
}

class TeacherCalendarScreen extends StatefulWidget {
  final List<TuitionSessionModel> initialSessions;
  final List<TeacherCalendarOption> students;

  const TeacherCalendarScreen({
    super.key,
    this.initialSessions = const [],
    this.students = const [],
  });

  @override
  State<TeacherCalendarScreen> createState() => _TeacherCalendarScreenState();
}

class _TeacherCalendarScreenState extends State<TeacherCalendarScreen> {
  late List<TuitionSessionModel> _sessions;

  @override
  void initState() {
    super.initState();
    _sessions = List<TuitionSessionModel>.from(widget.initialSessions);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _sessions.length,
        itemBuilder: (ctx, idx) {
          final s = _sessions[idx];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.event)),
              title: Text('${s.studentName} — ${s.subject}'),
              subtitle: Text(
                '${DateFormat('EEE, dd MMM • hh:mm a').format(s.startTime)}\n'
                    'Topic: ${s.topicTaught ?? 'Not recorded yet'}',
              ),
              isThreeLine: true,
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateSessionDialog,
        icon: const Icon(Icons.add),
        label: const Text('New 1-to-1 Session'),
      ),
    );
  }

  Future<void> _showCreateSessionDialog() async {
    String? selectedStudentId =
    widget.students.isNotEmpty ? widget.students.first.id : null;
    final subjectCtrl = TextEditingController(text: 'Mathematics');
    final linkCtrl = TextEditingController();

    final created = await showDialog<TuitionSessionModel>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Schedule 1-to-1 Session (No Approval Needed)'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.students.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: selectedStudentId,
                  items: widget.students
                      .map(
                        (st) => DropdownMenuItem(
                      value: st.id,
                      child: Text('${st.name} (${st.gradeClass})'),
                    ),
                  )
                      .toList(),
                  onChanged: (val) => setDialogState(() => selectedStudentId = val),
                  decoration: const InputDecoration(
                    labelText: 'Select Student',
                    border: OutlineInputBorder(),
                  ),
                ),
              if (widget.students.isNotEmpty) const SizedBox(height: 12),
              TextField(
                controller: subjectCtrl,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: linkCtrl,
                decoration: const InputDecoration(
                  labelText: 'Google Meet Link (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                TeacherCalendarOption? student;
                for (final s in widget.students) {
                  if (s.id == selectedStudentId) {
                    student = s;
                    break;
                  }
                }
                final session = TuitionSessionModel(
                  id: 'SES-${DateTime.now().millisecondsSinceEpoch}',
                  studentId: student?.id ?? 'S-01',
                  studentName: student?.name ?? 'Student',
                  teacherId: 'T-101',
                  teacherName: 'Anjali Menon',
                  subject: subjectCtrl.text.trim(),
                  startTime: DateTime.now().add(const Duration(days: 1)),
                  endTime: DateTime.now().add(const Duration(days: 1, hours: 1)),
                  meetLink: linkCtrl.text.trim().isEmpty ? null : linkCtrl.text.trim(),
                );
                Navigator.pop(ctx, session);
              },
              child: const Text('Create Session'),
            ),
          ],
        ),
      ),
    );

    subjectCtrl.dispose();
    linkCtrl.dispose();

    if (created != null && mounted) {
      setState(() => _sessions.add(created));
    }
  }
}