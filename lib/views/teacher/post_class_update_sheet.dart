import 'package:flutter/material.dart';
import '../../data/models/session_model.dart';
import '../../data/models/homework_model.dart';

class PostClassUpdateSheet extends StatefulWidget {
  final TuitionSessionModel session;
  final void Function(TuitionSessionModel updatedSession)? onSubmitted;
  final void Function(HomeworkModel homework)? onHomeworkAssigned;

  const PostClassUpdateSheet({
    super.key,
    required this.session,
    this.onSubmitted,
    this.onHomeworkAssigned,
  });

  @override
  State<PostClassUpdateSheet> createState() => _PostClassUpdateSheetState();
}

class _PostClassUpdateSheetState extends State<PostClassUpdateSheet> {
  late final TextEditingController _topicCtrl;
  late final TextEditingController _remarkCtrl;
  final TextEditingController _hwTitleCtrl = TextEditingController();
  final TextEditingController _hwDescCtrl = TextEditingController();
  bool _assignHomework = false;

  @override
  void initState() {
    super.initState();
    _topicCtrl = TextEditingController(text: widget.session.topicTaught ?? '');
    _remarkCtrl = TextEditingController(text: widget.session.dailyRemark ?? '');
  }

  @override
  void dispose() {
    _topicCtrl.dispose();
    _remarkCtrl.dispose();
    _hwTitleCtrl.dispose();
    _hwDescCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Post-Class Update: ${widget.session.studentName}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Save once — updates Academic Calendar, Daily Remarks & Homework automatically.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _topicCtrl,
              decoration: const InputDecoration(
                labelText: 'Topic Taught (Routes to Academic Calendar)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _remarkCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Individual Daily Remark (Parent Only)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Assign Homework in this Update'),
              value: _assignHomework,
              onChanged: (val) => setState(() => _assignHomework = val),
            ),
            if (_assignHomework) ...[
              TextField(
                controller: _hwTitleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Homework Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _hwDescCtrl,
                decoration: const InputDecoration(
                  labelText: 'Homework Instructions',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final updated = TuitionSessionModel(
                  id: widget.session.id,
                  studentId: widget.session.studentId,
                  studentName: widget.session.studentName,
                  teacherId: widget.session.teacherId,
                  teacherName: widget.session.teacherName,
                  subject: widget.session.subject,
                  startTime: widget.session.startTime,
                  endTime: widget.session.endTime,
                  meetLink: widget.session.meetLink,
                  attendanceStatus: widget.session.attendanceStatus,
                  topicTaught: _topicCtrl.text.trim(),
                  dailyRemark: _remarkCtrl.text.trim(),
                  sharedGroupKey: widget.session.sharedGroupKey,
                );
                widget.onSubmitted?.call(updated);

                if (_assignHomework && _hwTitleCtrl.text.trim().isNotEmpty) {
                  widget.onHomeworkAssigned?.call(
                    HomeworkModel(
                      id: 'HW-${DateTime.now().millisecondsSinceEpoch}',
                      studentId: widget.session.studentId,
                      subject: widget.session.subject,
                      title: _hwTitleCtrl.text.trim(),
                      description: _hwDescCtrl.text.trim(),
                      dueDate: DateTime.now().add(const Duration(days: 2)),
                    ),
                  );
                }

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Session update saved & routed to child records.')),
                );
              },
              child: const Text('Submit & Route Update'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}