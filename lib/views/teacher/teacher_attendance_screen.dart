import 'package:flutter/material.dart';

import '../../data/services/TeacherService.dart';

enum _AttendanceChoice { present, absent, late }

enum _StatusFilter { all, present, absent, late }

class _AssignedClassOption {
  final int classId;
  final int divisionId;
  final String label;

  const _AssignedClassOption({
    required this.classId,
    required this.divisionId,
    required this.label,
  });

  String get key => '$classId-$divisionId';
}

class AttendanceMarkingScreen extends StatefulWidget {
  final TeacherService? teacherService;

  const AttendanceMarkingScreen({
    super.key,
    this.teacherService,
  });

  @override
  State<AttendanceMarkingScreen> createState() => _AttendanceMarkingScreenState();
}

class _AttendanceMarkingScreenState extends State<AttendanceMarkingScreen>
    with SingleTickerProviderStateMixin {
  static const Color _navy = Color(0xFF141E46);

  late final TabController _tabController;
  late final TeacherService _teacherService;

  int? _teacherId;
  List<_AssignedClassOption> _assignedClasses = const [];
  String? _selectedAssignmentKey;

  // Mark tab state
  bool _isLoadingStudents = false;
  bool _isSubmitting = false;
  List _students = const [];
  final Map<int, _AttendanceChoice> _studentChoices = <int, _AttendanceChoice>{};
  String _markStudentSearch = '';

  // Records tab state
  bool _isLoadingRecords = false;
  String? _recordsError;
  List _records = const [];
  DateTime _selectedDate = DateTime.now();
  bool _filterByDate = true;
  _StatusFilter _statusFilter = _StatusFilter.all;
  final TextEditingController _recordSearchController = TextEditingController();
  String _recordStudentSearch = '';
  final Set<int> _busyIds = <int>{};

  @override
  void initState() {
  super.initState();
  _tabController = TabController(length: 2, vsync: this);
  _teacherService = widget.teacherService ?? TeacherService();

  WidgetsBinding.instance.addPostFrameCallback((_) {
  if (mounted) {
  _bootstrap();
  }
  });
  }

  @override
  void dispose() {
  _tabController.dispose();
  _recordSearchController.dispose();
  super.dispose();
  }

  bool _isSuccess(dynamic raw) {
  return raw == true ||
  raw == 1 ||
  raw?.toString().toLowerCase() == 'true';
  }

  int _toInt(dynamic raw, {int fallback = 0}) {
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  return int.tryParse((raw ?? '').toString()) ?? fallback;
  }

  String _formatApiDate(DateTime d) {
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$m-$day';
  }

  Map<String, dynamic> _nestedMap(Map<String, dynamic> row, String key) {
  final dynamic raw = row[key];
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) return Map<String, dynamic>.from(raw);
  return const {};
  }

  List _toMapList(dynamic raw) {
  if (raw is! List) return const [];
  final List out = [];
  for (final item in raw) {
  if (item is Map<String, dynamic>) {
  out.add(item);
  } else if (item is Map) {
  out.add(Map<String, dynamic>.from(item));
  }
  }
  return out;
  }

  Map<String, int> _flagsForChoice(_AttendanceChoice choice) {
  switch (choice) {
  case _AttendanceChoice.present:
  return {'present': 1, 'absent': 0, 'late': 0};
  case _AttendanceChoice.absent:
  return {'present': 0, 'absent': 1, 'late': 0};
  case _AttendanceChoice.late:
  return {'present': 0, 'absent': 0, 'late': 1};
  }
  }

  _AttendanceChoice _choiceFromFlags(Map<String, dynamic> row) {
  if (_toInt(row['late']) == 1) return _AttendanceChoice.late;
  if (_toInt(row['absent']) == 1) return _AttendanceChoice.absent;
  return _AttendanceChoice.present;
  }

  _AssignedClassOption? get _selectedAssignment {
  if (_selectedAssignmentKey == null) return null;
  for (final opt in _assignedClasses) {
  if (opt.key == _selectedAssignmentKey) return opt;
  }
  return null;
  }

  Future<void> _bootstrap() async {
  final int? teacherId = await _teacherService.getStoredTeacherId();
  if (!mounted) return;
  setState(() => _teacherId = teacherId);

  final Map<String, dynamic> assignedRes =
  await _teacherService.getAssignedClasses(teacherId: teacherId);
  if (!mounted) return;

  final rows = _toMapList(assignedRes['data']);
  final List<_AssignedClassOption> options = [];
  final Set<String> seen = {};

  for (final row in rows) {
  final int classId = _toInt(row['class_id']);
  final int divisionId = _toInt(row['division_id']);
  if (classId <= 0 && divisionId <= 0) continue;

  final schoolClass = _nestedMap(row, 'school_class');
  final division = _nestedMap(row, 'division');
  final String className =
  (schoolClass['name'] ?? 'Class $classId').toString().trim();
  final String divName =
  (division['name'] ?? 'Div $divisionId').toString().trim();

  final opt = _AssignedClassOption(
  classId: classId,
  divisionId: divisionId,
  label: '$className • Div $divName',
  );
  if (seen.add(opt.key)) {
  options.add(opt);
  }
  }

  setState(() {
  _assignedClasses = options;
  _selectedAssignmentKey = options.isNotEmpty ? options.first.key : null;
  });

  await Future.wait([
  _fetchStudents(),
  _fetchRecords(),
  ]);
  }

  Future<void> _fetchStudents() async {
  final assignment = _selectedAssignment;
  if (assignment == null) {
  setState(() {
  _students = const [];
  _studentChoices.clear();
  });
  return;
  }

  setState(() => _isLoadingStudents = true);
  try {
  final Map<String, dynamic> response =
  await _teacherService.getStudentsByClassDivision(
  classId: assignment.classId,
  divisionId: assignment.divisionId,
  );
  if (!mounted) return;

  final students = _toMapList(response['data']);
  final Map<int, _AttendanceChoice> choices = {};
  for (final s in students) {
  final int id = _toInt(s['id']);
  if (id > 0) {
  choices[id] = _studentChoices[id] ?? _AttendanceChoice.present;
  }
  }

  setState(() {
  _students = students;
  _studentChoices
  ..clear()
  ..addAll(choices);
  _isLoadingStudents = false;
  });
  } catch (e) {
  debugPrint('_fetchStudents error: $e');
  if (!mounted) return;
  setState(() {
  _students = const [];
  _isLoadingStudents = false;
  });
  }
  }

  Future<void> _submitAttendance() async {
  final assignment = _selectedAssignment;
  if (assignment == null) {
  _showSnack('No assigned class/division found.');
  return;
  }
  if (_students.isEmpty) {
  _showSnack('No students found for this class and division.');
  return;
  }
  if (_isSubmitting) return;

  final int teacherId = _teacherId ?? 0;
  final List payload = [];
  for (final student in _students) {
  final int studentId = _toInt(student['id']);
  if (studentId <= 0) continue;
  final choice = _studentChoices[studentId] ?? _AttendanceChoice.present;
  payload.add({
  'student_id': studentId,
  'class_id': assignment.classId,
  'division_id': assignment.divisionId,
  'teacher_id': teacherId,
  ..._flagsForChoice(choice),
  });
  }

  setState(() => _isSubmitting = true);
  try {
  final Map<String, dynamic> response =
  await _teacherService.addAttendance(payload);
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  _showSnack(msg.isNotEmpty ? msg : 'Attendance added successfully.');
  await _fetchRecords();
  if (mounted) _tabController.animateTo(1);
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to submit attendance.');
  }
  } catch (e) {
  debugPrint('_submitAttendance error: $e');
  if (mounted) _showSnack('Error submitting attendance.');
  } finally {
  if (mounted) setState(() => _isSubmitting = false);
  }
  }

  Future<void> _fetchRecords() async {
  setState(() {
  _isLoadingRecords = true;
  _recordsError = null;
  });

  int? present;
  int? absent;
  int? lateFlag;
  switch (_statusFilter) {
  case _StatusFilter.all:
  break;
  case _StatusFilter.present:
  present = 1;
  absent = 0;
  lateFlag = 0;
  break;
  case _StatusFilter.absent:
  present = 0;
  absent = 1;
  lateFlag = 0;
  break;
  case _StatusFilter.late:
  present = 0;
  absent = 0;
  lateFlag = 1;
  break;
  }

  final assignment = _selectedAssignment;

  try {
  final Map<String, dynamic> response =
  await _teacherService.getAttendanceList(
  teacherId: _teacherId,
  classId: assignment?.classId,
  divisionId: assignment?.divisionId,
  createdAt: _filterByDate ? _formatApiDate(_selectedDate) : null,
  present: present,
  absent: absent,
  late: lateFlag,
  );
  if (!mounted) return;

  final rows = _toMapList(response['data']);
  final String msg = (response['message'] ?? '').toString().trim();

  setState(() {
  _records = rows;
  _isLoadingRecords = false;
  if (rows.isEmpty) {
  _recordsError = msg.isNotEmpty ? msg : 'No attendance records found.';
  }
  });
  } catch (e) {
  debugPrint('_fetchRecords error: $e');
  if (!mounted) return;
  setState(() {
  _records = const [];
  _isLoadingRecords = false;
  _recordsError = 'Failed to load attendance.';
  });
  }
  }

  Future<void> _pickRecordDate() async {
  final picked = await showDatePicker(
  context: context,
  initialDate: _selectedDate,
  firstDate: DateTime(2024, 1, 1),
  lastDate: DateTime(2030, 12, 31),
  );
  if (picked == null || !mounted) return;
  setState(() {
  _selectedDate = picked;
  _filterByDate = true;
  });
  await _fetchRecords();
  }

  Future<void> _editRecord(Map<String, dynamic> row) async {
  final int id = _toInt(row['id']);
  if (id <= 0 || _busyIds.contains(id)) return;

  _AttendanceChoice choice = _choiceFromFlags(row);
  final int studentId = _toInt(row['student_id']);
  final int classId = _toInt(row['class_id'], fallback: 1);
  final int divisionId = _toInt(row['division_id'], fallback: 1);
  final int teacherId = _toInt(row['teacher_id'], fallback: _teacherId ?? 0);

  final picked = await showDialog<_AttendanceChoice>(
  context: context,
  builder: (ctx) => StatefulBuilder(
  builder: (ctx, setDialogState) => AlertDialog(
  title: Text('Update Attendance #$id'),
  content: Column(
  mainAxisSize: MainAxisSize.min,
  children: [
  RadioListTile<_AttendanceChoice>(
  title: const Text('Present'),
  value: _AttendanceChoice.present,
  groupValue: choice,
  onChanged: (v) => setDialogState(() => choice = v!),
  ),
  RadioListTile<_AttendanceChoice>(
  title: const Text('Absent'),
  value: _AttendanceChoice.absent,
  groupValue: choice,
  onChanged: (v) => setDialogState(() => choice = v!),
  ),
  RadioListTile<_AttendanceChoice>(
  title: const Text('Late'),
  value: _AttendanceChoice.late,
  groupValue: choice,
  onChanged: (v) => setDialogState(() => choice = v!),
  ),
  ],
  ),
  actions: [
  TextButton(
  onPressed: () => Navigator.pop(ctx),
  child: const Text('Cancel'),
  ),
  FilledButton(
  onPressed: () => Navigator.pop(ctx, choice),
  child: const Text('Update'),
  ),
  ],
  ),
  ),
  );
  if (picked == null || !mounted) return;

  final flags = _flagsForChoice(picked);
  setState(() => _busyIds.add(id));
  try {
  final res = await _teacherService.updateAttendance(
  attendanceId: id,
  studentId: studentId,
  classId: classId,
  divisionId: divisionId,
  teacherId: teacherId,
  present: flags['present']!,
  absent: flags['absent']!,
  late: flags['late']!,
  );
  if (!mounted) return;
  final ok = _isSuccess(res['success']);
  final msg = (res['message'] ?? '').toString().trim();
  if (ok) {
  _showSnack(msg.isNotEmpty ? msg : 'Attendance updated successfully.');
  await _fetchRecords();
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to update attendance.');
  }
  } finally {
  if (mounted) setState(() => _busyIds.remove(id));
  }
  }

  Future<void> _deleteRecord(Map<String, dynamic> row) async {
  final int id = _toInt(row['id']);
  if (id <= 0 || _busyIds.contains(id)) return;

  final confirmed = await showDialog<bool>(
  context: context,
  builder: (ctx) => AlertDialog(
  title: const Text('Delete Attendance'),
  content: Text('Delete attendance record #$id?'),
  actions: [
  TextButton(
  onPressed: () => Navigator.pop(ctx, false),
  child: const Text('Cancel'),
  ),
  FilledButton(
  style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
  onPressed: () => Navigator.pop(ctx, true),
  child: const Text('Delete'),
  ),
  ],
  ),
  );
  if (confirmed != true || !mounted) return;

  setState(() => _busyIds.add(id));
  try {
  final res = await _teacherService.deleteAttendance(attendanceId: id);
  if (!mounted) return;
  final ok = _isSuccess(res['success']);
  final msg = (res['message'] ?? '').toString().trim();
  if (ok) {
  setState(() {
  _records = _records.where((r) => _toInt(r['id']) != id).toList();
  if (_records.isEmpty) {
  _recordsError = 'No attendance records found.';
  }
  });
  _showSnack(msg.isNotEmpty ? msg : 'Attendance deleted successfully.');
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to delete attendance.');
  }
  } finally {
  if (mounted) setState(() => _busyIds.remove(id));
  }
  }

  void _showSnack(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text(message)),
  );
  }

  @override
  Widget build(BuildContext context) {
  return Scaffold(
  appBar: AppBar(
  backgroundColor: _navy,
  foregroundColor: Colors.white,
  title: const Text(
  'Attendance',
  style: TextStyle(color: Colors.white),
  ),
  bottom: TabBar(
  controller: _tabController,
  labelColor: Colors.white,
  unselectedLabelColor: Colors.white70,
  indicatorColor: Colors.white,
  indicatorWeight: 3,
  tabs: const [
  Tab(text: 'Mark attendance'),
  Tab(text: 'Records'),
  ],
  ),
  ),
  body: TabBarView(
  controller: _tabController,
  children: [
  _buildMarkTab(),
  _buildRecordsTab(),
  ],
  ),
  );
  }

  Widget _buildMarkTab() {
  final String q = _markStudentSearch.trim().toLowerCase();
  final filteredStudents = q.isEmpty
  ? _students
      : _students.where((s) {
  final name = (s['name'] ?? '').toString().toLowerCase();
  return name.contains(q);
  }).toList();

  return Column(
  children: [
  Padding(
  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
  child: Column(
  children: [
  DropdownButtonFormField<String>(
  value: _selectedAssignmentKey,
  decoration: const InputDecoration(
  labelText: 'Assigned Class & Division',
  border: OutlineInputBorder(),
  isDense: true,
  ),
  items: _assignedClasses
      .map(
  (opt) => DropdownMenuItem<String>(
  value: opt.key,
  child: Text(opt.label),
  ),
  )
      .toList(),
  onChanged: (val) async {
  if (val == null) return;
  setState(() => _selectedAssignmentKey = val);
  await Future.wait([_fetchStudents(), _fetchRecords()]);
  },
  ),
  const SizedBox(height: 8),
  TextField(
  decoration: const InputDecoration(
  hintText: 'Search student by name',
  prefixIcon: Icon(Icons.search),
  border: OutlineInputBorder(),
  isDense: true,
  ),
  onChanged: (v) => setState(() => _markStudentSearch = v),
  ),
  ],
  ),
  ),
  Expanded(
  child: _isLoadingStudents
  ? const Center(child: CircularProgressIndicator())
      : filteredStudents.isEmpty
  ? const Center(
  child: Text(
  'No students found for selected class & division.',
  style: TextStyle(color: Colors.grey),
  ),
  )
      : ListView.separated(
  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
  itemCount: filteredStudents.length,
  separatorBuilder: (_, __) => const SizedBox(height: 8),
  itemBuilder: (context, index) {
  final student = filteredStudents[index];
  final int id = _toInt(student['id']);
  final String name =
  (student['name'] ?? 'Student').toString().trim();
  final choice =
  _studentChoices[id] ?? _AttendanceChoice.present;

  return Card(
  child: Padding(
  padding: const EdgeInsets.all(12),
  child: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
  Text(
  name,
  style: const TextStyle(
  fontWeight: FontWeight.w600,
  fontSize: 15,
  ),
  ),
  const SizedBox(height: 8),
    SegmentedButton<_AttendanceChoice>(
      segments: const [
        ButtonSegment(
          value: _AttendanceChoice.present,
          label: Text('Present',style: TextStyle(fontSize: 12),),
        ),
        ButtonSegment(
          value: _AttendanceChoice.absent,
          label: Text('Absent',style: TextStyle(fontSize: 12)),
        ),
        ButtonSegment(
          value: _AttendanceChoice.late,
          label: Text('Late',style: TextStyle(fontSize: 12)),
        ),
      ],
      selected: {choice},
      onSelectionChanged: (s) => setState(
            () => _studentChoices[id] = s.first,
      ),
    ) ,



  ],
  ),
  ),
  );
  },
  ),
  ),
  Padding(
  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
  child: SizedBox(
  width: double.infinity,
  height: 48,
  child: FilledButton(
  style: FilledButton.styleFrom(backgroundColor: _navy),
  onPressed: _isSubmitting ? null : _submitAttendance,
  child: _isSubmitting
  ? const SizedBox(
  width: 20,
  height: 20,
  child: CircularProgressIndicator(
  strokeWidth: 2,
  color: Colors.white,
  ),
  )
      : const Text('Submit Attendance'),
  ),
  ),
  ),
  ],
  );
  }

  Widget _buildRecordsTab() {
  final String q = _recordStudentSearch.trim().toLowerCase();
  final visibleRecords = q.isEmpty
  ? _records
      : _records.where((row) {
  final student = _nestedMap(row, 'student');
  final name = (student['name'] ?? '').toString().toLowerCase();
  return name.contains(q);
  }).toList();

  return Column(
  children: [
  Padding(
  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
  child: Column(
  children: [
  TextField(
  controller: _recordSearchController,
  decoration: const InputDecoration(
  hintText: 'Search record by student name',
  prefixIcon: Icon(Icons.search),
  border: OutlineInputBorder(),
  isDense: true,
  ),
  onChanged: (v) => setState(() => _recordStudentSearch = v),
  ),
  const SizedBox(height: 8),
  Row(
  children: [
  Expanded(
  child: OutlinedButton.icon(
  onPressed: _pickRecordDate,
  icon: const Icon(Icons.calendar_today, size: 18),
  label: Text(
  _filterByDate
  ? 'Date: ${_formatApiDate(_selectedDate)}'
      : 'Date: All',
  ),
  ),
  ),
  const SizedBox(width: 8),
  FilterChip(
  label: const Text('By Date'),
  selected: _filterByDate,
  onSelected: (v) async {
  setState(() => _filterByDate = v);
  await _fetchRecords();
  },
  ),
  ],
  ),
  const SizedBox(height: 8),
  Row(
  children: [
  Expanded(
  child: DropdownButtonFormField<_StatusFilter>(
  value: _statusFilter,
  decoration: const InputDecoration(
  labelText: 'Status',
  border: OutlineInputBorder(),
  isDense: true,
  ),
  items: const [
  DropdownMenuItem(
  value: _StatusFilter.all,
  child: Text('All'),
  ),
  DropdownMenuItem(
  value: _StatusFilter.present,
  child: Text('Present'),
  ),
  DropdownMenuItem(
  value: _StatusFilter.absent,
  child: Text('Absent'),
  ),
  DropdownMenuItem(
  value: _StatusFilter.late,
  child: Text('Late'),
  ),
  ],
  onChanged: (v) async {
  if (v == null) return;
  setState(() => _statusFilter = v);
  await _fetchRecords();
  },
  ),
  ),
  const SizedBox(width: 8),
  FilledButton.tonal(
  onPressed: _isLoadingRecords ? null : _fetchRecords,
  child: const Text('Refresh'),
  ),
  ],
  ),
  ],
  ),
  ),
  Expanded(
  child: _isLoadingRecords
  ? const Center(child: CircularProgressIndicator())
      : visibleRecords.isEmpty
  ? Center(
  child: Text(
  _recordsError ?? 'No attendance records found.',
  style: const TextStyle(color: Colors.grey),
  ),
  )
      : ListView.separated(
  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
  itemCount: visibleRecords.length,
  separatorBuilder: (_, __) => const SizedBox(height: 8),
  itemBuilder: (context, index) {
  final row = visibleRecords[index];
  final int id = _toInt(row['id']);
  final bool isBusy = _busyIds.contains(id);
  final student = _nestedMap(row, 'student');
  final schoolClass = _nestedMap(row, 'school_class');
  final division = _nestedMap(row, 'division');

  final String studentName =
  (student['name'] ?? '').toString().trim();
  final String studentLabel = studentName.isNotEmpty
  ? studentName
      : 'Class/Division Entry';

  final String className =
  (schoolClass['name'] ?? 'Class ${row['class_id']}')
      .toString();
  final String divName =
  (division['name'] ?? 'Div ${row['division_id']}')
      .toString();
  final String createdAt =
  (row['created_at'] ?? '').toString();

  final status = _choiceFromFlags(row);
  final String statusLabel = status == _AttendanceChoice.late
  ? 'Late'
      : (status == _AttendanceChoice.absent
  ? 'Absent'
      : 'Present');
  final Color statusColor =
  status == _AttendanceChoice.late
  ? Colors.orange
      : (status == _AttendanceChoice.absent
  ? Colors.redAccent
      : Colors.green);

  return Card(
  child: ListTile(
  title: Text(
  studentLabel,
  style:
  const TextStyle(fontWeight: FontWeight.w600),
  ),
  subtitle: Text(
  '$className • Div $divName'
  '${createdAt.isNotEmpty ? ' • $createdAt' : ''}\n'
  'Status: $statusLabel',
  ),
  isThreeLine: true,
  trailing: isBusy
  ? const SizedBox(
  width: 20,
  height: 20,
  child: CircularProgressIndicator(
  strokeWidth: 2,
  ),
  )
      : Row(
  mainAxisSize: MainAxisSize.min,
  children: [
  IconButton(
  tooltip: 'Edit',
  icon: Icon(
  Icons.edit_outlined,
  color: statusColor,
  ),
  onPressed: () => _editRecord(row),
  ),
  IconButton(
  tooltip: 'Delete',
  icon: const Icon(
  Icons.delete_outline,
  color: Colors.redAccent,
  ),
  onPressed: () => _deleteRecord(row),
  ),
  ],
  ),
  ),
  );
  },
  ),
  ),
  ],
  );
  }
}