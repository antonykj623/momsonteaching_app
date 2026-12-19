import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TeacherHomeworkItem {
  final String id;
  final String title;
  final String subject;
  final String studentId;
  final DateTime dueDate;
  final bool isSubmitted;
  final String? teacherFeedback;

  const TeacherHomeworkItem({
    required this.id,
    required this.title,
    required this.subject,
    required this.studentId,
    required this.dueDate,
    this.isSubmitted = false,
    this.teacherFeedback,
  });

  TeacherHomeworkItem copyWith({String? teacherFeedback}) {
    return TeacherHomeworkItem(
      id: id,
      title: title,
      subject: subject,
      studentId: studentId,
      dueDate: dueDate,
      isSubmitted: isSubmitted,
      teacherFeedback: teacherFeedback ?? this.teacherFeedback,
    );
  }
}

class TeacherHomeworkScreen extends StatefulWidget {
  final List<TeacherHomeworkItem> initialHomeworks;

  const TeacherHomeworkScreen({
    super.key,
    this.initialHomeworks = const [],
  });

  @override
  State<TeacherHomeworkScreen> createState() => _TeacherHomeworkScreenState();
}

class _TeacherHomeworkScreenState extends State<TeacherHomeworkScreen> {
  late List<TeacherHomeworkItem> _homeworks;

  @override
  void initState() {
    super.initState();
    _homeworks = List<TeacherHomeworkItem>.from(widget.initialHomeworks);
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _homeworks.length,
      itemBuilder: (ctx, idx) {
        final hw = _homeworks[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text('${hw.title} (${hw.subject})'),
            subtitle: Text(
              'Student ID: ${hw.studentId} • Due: ${DateFormat('dd MMM').format(hw.dueDate)}\n'
                  'Status: ${hw.isSubmitted ? 'Submitted PDF Ready' : 'Pending Submission'}',
            ),
            isThreeLine: true,
            trailing: hw.isSubmitted
                ? ElevatedButton(
              onPressed: () => _showFeedbackDialog(idx, hw.teacherFeedback ?? ''),
              child: const Text('Review'),
            )
                : const Chip(label: Text('Awaiting')),
          ),
        );
      },
    );
  }

  Future<void> _showFeedbackDialog(int index, String existing) async {
    final ctrl = TextEditingController(text: existing);
    final feedback = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Homework Feedback'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: 'Teacher Remarks',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    ctrl.dispose();

    if (feedback != null && mounted) {
      setState(() {
        _homeworks[index] = _homeworks[index].copyWith(teacherFeedback: feedback);
      });
    }
  }
}