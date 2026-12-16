import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'homework_scanner_screen.dart';

class StaticHomeworkItem {
  final String id;
  final String studentId;
  final String subject;
  final String title;
  final String description;
  final DateTime dueDate;
  final bool isSubmitted;
  final bool isLocked;
  final String? teacherFeedback;

  const StaticHomeworkItem({
    required this.id,
    required this.studentId,
    required this.subject,
    required this.title,
    required this.description,
    required this.dueDate,
    this.isSubmitted = false,
    this.isLocked = false,
    this.teacherFeedback,
  });
}

class ParentHomeworkScreen extends StatefulWidget {
  final String? studentId;

  const ParentHomeworkScreen({
    super.key,
    this.studentId,
  });

  @override
  State<ParentHomeworkScreen> createState() => _ParentHomeworkScreenState();
}

class _ParentHomeworkScreenState extends State<ParentHomeworkScreen> {
  final List<StaticHomeworkItem> _homeworks = [
    StaticHomeworkItem(
      id: 'HW-101',
      studentId: 'S-01',
      subject: 'Mathematics',
      title: 'Fractions & Decimals Worksheet',
      description: 'Complete exercises 4.1 to 4.3 in the workbook and scan all pages.',
      dueDate: DateTime.now().add(const Duration(days: 2)),
      isSubmitted: false,
      isLocked: false,
    ),
    StaticHomeworkItem(
      id: 'HW-102',
      studentId: 'S-01',
      subject: 'English',
      title: 'Descriptive Paragraph Writing',
      description: 'Write a 150-word paragraph on a memorable family trip.',
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
      isSubmitted: true,
      isLocked: false,
      teacherFeedback: 'Good vocabulary and clear structure.',
    ),
    StaticHomeworkItem(
      id: 'HW-103',
      studentId: 'S-01',
      subject: 'Science',
      title: 'Plant Parts & Photosynthesis Diagram',
      description: 'Draw and label a leaf diagram showing stomata and chloroplasts.',
      dueDate: DateTime.now().subtract(const Duration(days: 5)),
      isSubmitted: false,
      isLocked: true,
    ),
  ];

  List<StaticHomeworkItem> get _filteredHomeworks {
    if (widget.studentId == null || widget.studentId!.isEmpty) {
      return _homeworks;
    }
    final matching =
    _homeworks.where((item) => item.studentId == widget.studentId).toList();
    return matching.isNotEmpty ? matching : _homeworks;
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredHomeworks;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (ctx, idx) {
        final hw = items[idx];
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
                    Expanded(
                      child: Text(
                        '${hw.subject}: ${hw.title}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Chip(
                      label: Text(
                        hw.isLocked
                            ? 'LOCKED'
                            : (hw.isSubmitted ? 'SUBMITTED' : 'PENDING'),
                      ),
                      backgroundColor: hw.isLocked
                          ? Colors.grey.shade300
                          : (hw.isSubmitted
                          ? Colors.green.shade100
                          : Colors.orange.shade100),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(hw.description),
                const SizedBox(height: 6),
                Text(
                  'Due: ${DateFormat('dd MMM yyyy, hh:mm a').format(hw.dueDate)}',
                  style: TextStyle(
                    color: hw.isLocked ? Colors.red : Colors.grey.shade700,
                    fontSize: 13,
                  ),
                ),
                if (hw.teacherFeedback != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('Teacher Feedback: ${hw.teacherFeedback}'),
                  ),
                ],
                const SizedBox(height: 12),
                if (!hw.isLocked)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.document_scanner),
                    label: Text(
                      hw.isSubmitted
                          ? 'Replace Submission (Scan PDF)'
                          : 'Scan Pages & Submit PDF',
                    ),
                    onPressed: () {
                      // Navigator.push(
                      //   context,
                      //   MaterialPageRoute(
                      //     builder: (_) => HomeworkScannerScreen(homework: hw),
                      //   ),
                      // );
                    },
                  )
                else
                  const Text(
                    'Deadline passed — submission is locked (read-only).',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}