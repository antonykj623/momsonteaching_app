import 'package:flutter/material.dart';

import '../../data/services/AdminServices.dart';

class MarkListScreen extends StatefulWidget {
  final AdminService? adminService;
  final int? initialExamId;

  const MarkListScreen({
    super.key,
    this.adminService,
    this.initialExamId,
  });

  @override
  State<MarkListScreen> createState() => _MarkListScreenState();
}

class _MarkListScreenState extends State<MarkListScreen> {
  late final AdminService _adminService;

  bool _isLoading = false;
  String? _errorMessage;

  List _marks = const [];
  List _exams = const [];
  List _students = const [];
  List _teachers = const [];

  int? _selectedExamId;
  int? _selectedStudentId;
  int? _selectedTeacherId;
  String _searchQuery = '';

  @override
  void initState() {
  super.initState();
  _adminService = widget.adminService ?? AdminService();
  _selectedExamId = widget.initialExamId;

  WidgetsBinding.instance.addPostFrameCallback((_) {
  if (mounted) {
  _loadInitialData();
  }
  });
  }

  int _toInt(dynamic raw, {int fallback = 0}) {
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  return int.tryParse((raw ?? '').toString()) ?? fallback;
  }

  double _toDouble(dynamic raw, {double fallback = 0}) {
  if (raw is double) return raw;
  if (raw is num) return raw.toDouble();
  return double.tryParse((raw ?? '').toString()) ?? fallback;
  }

  String _formatMark(double mark) {
  if (mark == mark.roundToDouble()) return mark.toInt().toString();
  return mark.toStringAsFixed(1);
  }

  List _toMapList(dynamic raw) {
  if (raw is! List) return const [];
  final List list = [];
  for (final item in raw) {
  if (item is Map<String, dynamic>) {
  list.add(item);
  } else if (item is Map) {
  list.add(Map<String, dynamic>.from(item));
  }
  }
  return list;
  }

  Future<void> _loadInitialData() async {
  setState(() {
  _isLoading = true;
  _errorMessage = null;
  });

  try {
  final results = await Future.wait([
  _adminService.getExams(),
  _adminService.getStudents(),
  _adminService.getUsersByType(userType: 3),
  ]);

  if (!mounted) return;

  final List exams =
  _toMapList((results[0] as Map<String, dynamic>)['data']);
  final List students =
  _toMapList((results[1] as Map<String, dynamic>)['data']);
  final List teachers =
  _toMapList((results[2] as Map<String, dynamic>)['data']);

  setState(() {
  _exams = exams;
  _students = students;
  _teachers = teachers;
  if (_selectedExamId != null &&
  !exams.any((e) => _toInt(e['id']) == _selectedExamId)) {
  _selectedExamId = null;
  }
  });

  await _fetchMarks(showLoader: true);
  } catch (e) {
  debugPrint('_loadInitialData error: $e');
  if (!mounted) return;
  await _fetchMarks(showLoader: true);
  }
  }

  Future<void> _fetchMarks({bool showLoader = true}) async {
  if (showLoader) {
  setState(() {
  _isLoading = true;
  _errorMessage = null;
  });
  }

  try {
  final Map<String, dynamic> response = await _adminService.getMarkList(
  examId: _selectedExamId,
  studentId: _selectedStudentId,
  teacherId: _selectedTeacherId,
  );
  if (!mounted) return;

  final List rows = _toMapList(response['data']);
  final String msg = (response['message'] ?? '').toString().trim();

  setState(() {
  _marks = rows;
  if (showLoader) _isLoading = false;
  if (rows.isEmpty) {
  _errorMessage = msg.isNotEmpty ? msg : 'No marks found.';
  } else {
  _errorMessage = null;
  }
  });
  } catch (e) {
  debugPrint('_fetchMarks error: $e');
  if (!mounted) return;
  setState(() {
  _marks = const [];
  if (showLoader) _isLoading = false;
  _errorMessage = 'Failed to load mark list.';
  });
  }
  }

  String _examName(int examId) {
  final match = _exams.where((e) => _toInt(e['id']) == examId);
  if (match.isEmpty) return 'Exam #$examId';
  return (match.first['name'] ?? 'Exam #$examId').toString().trim();
  }

  String _studentName(int studentId) {
  final match = _students.where((s) => _toInt(s['id']) == studentId);
  if (match.isEmpty) return 'Student #$studentId';
  return (match.first['name'] ?? 'Student #$studentId').toString().trim();
  }

  String _teacherName(int teacherId) {
  final match = _teachers.where((t) => _toInt(t['id']) == teacherId);
  if (match.isEmpty) return 'Teacher #$teacherId';
  return (match.first['name'] ?? 'Teacher #$teacherId').toString().trim();
  }

  List get _filteredMarks {
  final String q = _searchQuery.trim().toLowerCase();
  if (q.isEmpty) return _marks;
  return _marks.where((m) {
  final int studentId = _toInt(m['student_id']);
  final int examId = _toInt(m['exam_id']);
  final String student = _studentName(studentId).toLowerCase();
  final String exam = _examName(examId).toLowerCase();
  final String remarks = (m['remarks'] ?? '').toString().toLowerCase();
  return student.contains(q) || exam.contains(q) || remarks.contains(q);
  }).toList();
  }

  void _clearFilters() {
  setState(() {
  _selectedExamId = null;
  _selectedStudentId = null;
  _selectedTeacherId = null;
  _searchQuery = '';
  });
  _fetchMarks(showLoader: true);
  }

  @override
  Widget build(BuildContext context) {
  final List visibleMarks = _filteredMarks;

  final double avgMark = visibleMarks.isEmpty
  ? 0
      : visibleMarks
      .map((m) => _toDouble(m['given_mark']))
      .reduce((a, b) => a + b) /
  visibleMarks.length;

  final double maxMark = visibleMarks.isEmpty
  ? 0
      : visibleMarks
      .map((m) => _toDouble(m['given_mark']))
      .reduce((a, b) => a > b ? a : b);

  final bool hasFilters = _selectedExamId != null ||
  _selectedStudentId != null ||
  _selectedTeacherId != null ||
  _searchQuery.isNotEmpty;

  return Scaffold(
  appBar: AppBar(
  title: const Text('Mark List'),
  actions: [
  IconButton(
  tooltip: 'Refresh',
  onPressed: _isLoading ? null : () => _fetchMarks(showLoader: true),
  icon: const Icon(Icons.refresh),
  ),
  ],
  ),
  body: Column(
  children: [
  Padding(
  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
  child: Column(
  children: [
  DropdownButtonFormField<int?>(
  value: _exams.any((e) => _toInt(e['id']) == _selectedExamId)
  ? _selectedExamId
      : null,
  decoration: const InputDecoration(
  labelText: 'Filter by Exam',
  prefixIcon: Icon(Icons.assignment_outlined),
  border: OutlineInputBorder(),
  isDense: true,
  ),
  items: [
  const DropdownMenuItem<int?>(
  value: null,
  child: Text('All Exams'),
  ),
  ..._exams.map(
  (e) => DropdownMenuItem<int?>(
  value: _toInt(e['id']),
  child: Text(
  (e['name'] ?? 'Exam #${e['id']}').toString(),
  overflow: TextOverflow.ellipsis,
  ),
  ),
  ),
  ],
  onChanged: _isLoading
  ? null
      : (val) async {
  setState(() => _selectedExamId = val);
  await _fetchMarks(showLoader: true);
  },
  ),
  const SizedBox(height: 8),
  Row(
  children: [
  Expanded(
  child: DropdownButtonFormField<int?>(
  value: _students
      .any((s) => _toInt(s['id']) == _selectedStudentId)
  ? _selectedStudentId
      : null,
  decoration: const InputDecoration(
  labelText: 'Student',
  border: OutlineInputBorder(),
  isDense: true,
  ),
  items: [
  const DropdownMenuItem<int?>(
  value: null,
  child: Text('All Students'),
  ),
  ..._students.map(
  (s) => DropdownMenuItem<int?>(
  value: _toInt(s['id']),
  child: Text(
  (s['name'] ?? 'Student').toString(),
  overflow: TextOverflow.ellipsis,
  ),
  ),
  ),
  ],
  onChanged: _isLoading
  ? null
      : (val) async {
  setState(() => _selectedStudentId = val);
  await _fetchMarks(showLoader: true);
  },
  ),
  ),
  const SizedBox(width: 8),
  Expanded(
  child: DropdownButtonFormField<int?>(
  value: _teachers
      .any((t) => _toInt(t['id']) == _selectedTeacherId)
  ? _selectedTeacherId
      : null,
  decoration: const InputDecoration(
  labelText: 'Teacher',
  border: OutlineInputBorder(),
  isDense: true,
  ),
  items: [
  const DropdownMenuItem<int?>(
  value: null,
  child: Text('All Teachers'),
  ),
  ..._teachers.map(
  (t) => DropdownMenuItem<int?>(
  value: _toInt(t['id']),
  child: Text(
  (t['name'] ?? 'Teacher').toString(),
  overflow: TextOverflow.ellipsis,
  ),
  ),
  ),
  ],
  onChanged: _isLoading
  ? null
      : (val) async {
  setState(() => _selectedTeacherId = val);
  await _fetchMarks(showLoader: true);
  },
  ),
  ),
  if (hasFilters)
  IconButton(
  tooltip: 'Clear Filters',
  onPressed: _isLoading ? null : _clearFilters,
  icon: const Icon(Icons.filter_alt_off),
  ),
  ],
  ),
  const SizedBox(height: 8),
  TextField(
  decoration: const InputDecoration(
  hintText: 'Search student, exam, or remarks',
  prefixIcon: Icon(Icons.search),
  border: OutlineInputBorder(),
  isDense: true,
  ),
  onChanged: (value) => setState(() => _searchQuery = value),
  ),
  const SizedBox(height: 10),
  Row(
  children: [
  _MarkStatBox(
  label: 'Entries',
  value: visibleMarks.length.toString(),
  color: Colors.indigo,
  ),
  const SizedBox(width: 8),
  _MarkStatBox(
  label: 'Average',
  value: _formatMark(avgMark),
  color: Colors.teal,
  ),
  const SizedBox(width: 8),
  _MarkStatBox(
  label: 'Highest',
  value: _formatMark(maxMark),
  color: Colors.green,
  ),
  ],
  ),
  ],
  ),
  ),
  Expanded(
  child: _isLoading
  ? const Center(child: CircularProgressIndicator())
      : visibleMarks.isEmpty
  ? Center(
  child: Padding(
  padding: const EdgeInsets.all(24),
  child: Text(
  _errorMessage ?? 'No marks found.',
  textAlign: TextAlign.center,
  style: const TextStyle(color: Colors.grey),
  ),
  ),
  )
      : ListView.separated(
  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
  itemCount: visibleMarks.length,
  separatorBuilder: (_, __) => const SizedBox(height: 8),
  itemBuilder: (context, index) {
  final row = visibleMarks[index];
  final int examId = _toInt(row['exam_id']);
  final int studentId = _toInt(row['student_id']);
  final int teacherId = _toInt(row['teacher_id']);
  final double givenMark = _toDouble(row['given_mark']);
  final String remarks =
  (row['remarks'] ?? '').toString().trim();
  final String studentLabel = _studentName(studentId);

  return Card(
  child: ListTile(
  leading: CircleAvatar(
  backgroundColor:
  Colors.indigo.withValues(alpha: 0.14),
  child: Text(
  studentLabel.isNotEmpty
  ? studentLabel[0].toUpperCase()
      : 'S',
  style: const TextStyle(
  color: Colors.indigo,
  fontWeight: FontWeight.bold,
  ),
  ),
  ),
  title: Text(
  studentLabel,
  style: const TextStyle(
  fontWeight: FontWeight.w600,
  ),
  ),
  subtitle: Text(
  '${_examName(examId)} • ${_teacherName(teacherId)}'
  '${remarks.isNotEmpty ? '\nRemarks: $remarks' : ''}',
  ),
  isThreeLine: remarks.isNotEmpty,
  trailing: Container(
  padding: const EdgeInsets.symmetric(
  horizontal: 12,
  vertical: 6,
  ),
  decoration: BoxDecoration(
  color: Colors.green.withValues(alpha: 0.12),
  borderRadius: BorderRadius.circular(16),
  ),
  child: Text(
  _formatMark(givenMark),
  style: const TextStyle(
  color: Colors.green,
  fontWeight: FontWeight.bold,
  fontSize: 14,
  ),
  ),
  ),
  ),
  );
  },
  ),
  ),
  ],
  ),
  );
  }
}

class _MarkStatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MarkStatBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.28)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}