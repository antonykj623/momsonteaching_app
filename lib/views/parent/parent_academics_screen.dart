import 'package:flutter/material.dart';

class StaticTestResultItem {
  final String studentId;
  final String subject;
  final String topic;
  final String feedback;
  final int marksObtained;
  final int totalMarks;

  const StaticTestResultItem({
    required this.studentId,
    required this.subject,
    required this.topic,
    required this.feedback,
    required this.marksObtained,
    required this.totalMarks,
  });
}

class StaticStudyNoteItem {
  final String studentId;
  final String subject;
  final String topic;
  final String fileName;

  const StaticStudyNoteItem({
    required this.studentId,
    required this.subject,
    required this.topic,
    required this.fileName,
  });
}

class ParentAcademicsScreen extends StatefulWidget {
  final String? studentId;
  final String childName;

  const ParentAcademicsScreen({
    super.key,
    this.studentId,
    this.childName = 'Student Name',
  });

  @override
  State<ParentAcademicsScreen> createState() => _ParentAcademicsScreenState();
}

class _ParentAcademicsScreenState extends State<ParentAcademicsScreen> {
  final List<StaticTestResultItem> _tests = const [
    StaticTestResultItem(
      studentId: 'S-01',
      subject: 'Mathematics',
      topic: 'Unit Test 1 — Fractions & Decimals',
      feedback: 'Strong calculation speed; double-check word problems.',
      marksObtained: 23,
      totalMarks: 25,
    ),
    StaticTestResultItem(
      studentId: 'S-01',
      subject: 'English',
      topic: 'Reading Comprehension & Grammar',
      feedback: 'Clear answers and neat handwriting.',
      marksObtained: 21,
      totalMarks: 25,
    ),
  ];

  final List<StaticStudyNoteItem> _notes = const [
    StaticStudyNoteItem(
      studentId: 'S-01',
      subject: 'Mathematics',
      topic: 'Decimals Quick Revision Sheet',
      fileName: 'decimals_revision_notes.pdf',
    ),
    StaticStudyNoteItem(
      studentId: 'S-01',
      subject: 'Science',
      topic: 'Photosynthesis Summary & Diagrams',
      fileName: 'photosynthesis_notes.pdf',
    ),
  ];

  List<StaticTestResultItem> get _filteredTests {
    if (widget.studentId == null || widget.studentId!.isEmpty) {
      return _tests;
    }
    final matching =
    _tests.where((item) => item.studentId == widget.studentId).toList();
    return matching.isNotEmpty ? matching : _tests;
  }

  List<StaticStudyNoteItem> get _filteredNotes {
    if (widget.studentId == null || widget.studentId!.isEmpty) {
      return _notes;
    }
    final matching =
    _notes.where((item) => item.studentId == widget.studentId).toList();
    return matching.isNotEmpty ? matching : _notes;
  }

  @override
  Widget build(BuildContext context) {
    final tests = _filteredTests;
    final notes = _filteredNotes;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Test Results — ${widget.childName}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...tests.map(
              (t) => Card(
            child: ListTile(
              title: Text('${t.subject}: ${t.topic}'),
              subtitle: Text(t.feedback),
              trailing: Text(
                '${t.marksObtained}/${t.totalMarks}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Study Materials & Notes — ${widget.childName}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...notes.map(
              (n) => Card(
            child: ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: Text(n.topic),
              subtitle: Text('${n.subject} • ${n.fileName}'),
              trailing: const Icon(Icons.download),
            ),
          ),
        ),
      ],
    );
  }
}