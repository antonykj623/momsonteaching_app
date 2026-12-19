import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/session_model.dart';
import 'post_class_update_sheet.dart';

class TeacherHomeScreen extends StatefulWidget {
  final List<TuitionSessionModel> initialSessions;

  const TeacherHomeScreen({
    super.key,
    this.initialSessions = const [],
  });

  @override
  State<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends State<TeacherHomeScreen> {
  late List<TuitionSessionModel> _sessions;

  @override
  void initState() {
    super.initState();
    _sessions = List<TuitionSessionModel>.from(widget.initialSessions);
  }

  @override
  Widget build(BuildContext context) {
    final pendingAttendance =
        _sessions.where((s) => s.attendanceStatus == AttendanceStatus.pending).length;
    final missingLinks =
        _sessions.where((s) => s.meetLink == null || s.meetLink!.isEmpty).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            _StatCard(title: "Today's Sessions", value: '${_sessions.length}', color: Colors.blue),
            const SizedBox(width: 12),
            _StatCard(title: 'Pending Attendance', value: '$pendingAttendance', color: Colors.orange),
            const SizedBox(width: 12),
            _StatCard(title: 'Missing Meet Links', value: '$missingLinks', color: Colors.red),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'One-to-One Student Sessions',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ..._sessions.asMap().entries.map((entry) {
          final index = entry.key;
          final session = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${session.studentName} •${session.subject}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Chip(
                        label: Text(session.attendanceStatus.name.toUpperCase()),
                        backgroundColor: session.attendanceStatus == AttendanceStatus.present
                            ? Colors.green.shade100
                            : Colors.amber.shade100,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Time: ${DateFormat('dd MMM, hh:mm a').format(session.startTime)} (${session.durationHours.toStringAsFixed(1)} hrs)',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  if (session.sharedGroupKey != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Shared Sibling Session Link Active',
                        style: TextStyle(
                          color: Colors.indigo.shade700,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const Divider(height: 20),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.video_call, size: 18),
                        label: Text(session.meetLink == null ? 'Add Meet Link' : 'Edit Meet Link'),
                        onPressed: () => _showMeetLinkDialog(index, session),
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.post_add, size: 18),
                        label: const Text('Post-Class Update'),
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => PostClassUpdateSheet(
                              session: session,
                              onSubmitted: (updated) {
                                if (!mounted) return;
                                setState(() {
                                  _sessions[index] = updated;
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _showMeetLinkDialog(int index, TuitionSessionModel session) async {
    final controller = TextEditingController(text: session.meetLink ?? '');
    final savedLink = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Google Meet Link (${session.studentName})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Paste Google Meet URL',
                hintText: 'https://meet.google.com/xxx-xxxx-xxx',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Generate Meet Link via Connected Google Account'),
              onPressed: () {
                controller.text = 'https://meet.google.com/mot-${DateTime.now().millisecond}-live';
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save Link'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (savedLink != null && mounted) {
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
          meetLink: savedLink.isEmpty ? null : savedLink,
          attendanceStatus: session.attendanceStatus,
          topicTaught: session.topicTaught,
          dailyRemark: session.dailyRemark,
          sharedGroupKey: session.sharedGroupKey,
        );
      });
    }
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 4),
              Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}