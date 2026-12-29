import 'package:flutter/material.dart';

import '../../data/admin_model/class_models_entity.dart';
import '../../data/services/AdminServices.dart';

class ExamsScreen extends StatefulWidget {
  final AdminService? adminService;

  const ExamsScreen({
    super.key,
    this.adminService,
  });

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  late final AdminService _adminService;

  bool _isLoading = false;
  String? _errorMessage;

  List _exams = const [];
  List _classes = const [];
  List _divisions = const [];
  List _teachers = const [];
  List _students = const [];
  List _subjects = const [];

  int? _filterClassId;
  int? _filterDivisionId;
  int? _filterTeacherId;
  DateTime? _filterDate;
  String _searchQuery = '';
  final Set<int> _busyExamIds = <int>{};

  @override
  void initState() {
  super.initState();
  _adminService = widget.adminService ?? AdminService();

  WidgetsBinding.instance.addPostFrameCallback((_) {
  if (mounted) {
  _loadInitialData();
  }
  });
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

  String _formatYmd(DateTime date) {
  final String y = date.year.toString().padLeft(4, '0');
  final String m = date.month.toString().padLeft(2, '0');
  final String d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
  }

  T? _safeRead<T>(dynamic target, T? Function(dynamic d) reader) {
  if (target == null) return null;
  try {
  return reader(target);
  } on NoSuchMethodError {
  return null;
  }
  }

  List _toMapList(dynamic raw) {
  if (raw is Map<String, dynamic>) return [raw];
  if (raw is Map) return [Map<String, dynamic>.from(raw)];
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

  Map<String, dynamic> _nestedMap(Map<String, dynamic> item, String key) {
  final dynamic raw = item[key];
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) return Map<String, dynamic>.from(raw);
  return const {};
  }

  Future<void> _loadInitialData() async {
  setState(() {
  _isLoading = true;
  _errorMessage = null;
  });

  try {
  final results = await Future.wait([
  _adminService.getSchoolClasses(),
  _adminService.getDivisions(),
  _adminService.getUsersByType(userType: 3),
  _adminService.getStudents(),
  _adminService.getSubjects(),
  ]);

  if (!mounted) return;

  final ClassModelsEntity classesEntity = results[0] as ClassModelsEntity;
  final Map<String, dynamic> divisionsRes =
  results[1] as Map<String, dynamic>;
  final Map<String, dynamic> teachersRes =
  results[2] as Map<String, dynamic>;
  final Map<String, dynamic> studentsRes =
  results[3] as Map<String, dynamic>;
  final Map<String, dynamic> subjectsRes =
  results[4] as Map<String, dynamic>;

  final List<dynamic> rawClasses =
  (_safeRead(classesEntity, (d) => d.data) as List<dynamic>?) ??
  const [];
  final List classes = [];
  for (final row in rawClasses) {
  if (row is Map<String, dynamic>) {
  classes.add(row);
  } else if (row is Map) {
  classes.add(Map<String, dynamic>.from(row));
  } else {
  final int id = _toInt(_safeRead(row, (d) => d.id));
  final String name = '${_safeRead(row, (d) => d.name) ?? ''}'.trim();
  if (id > 0) {
  classes.add({'id': id, 'name': name.isEmpty ? 'Class $id' : name});
  }
  }
  }

  setState(() {
  _classes = classes;
  _divisions = _toMapList(divisionsRes['data']);
  _teachers = _toMapList(teachersRes['data']);
  _students = _toMapList(studentsRes['data']);
  _subjects = _toMapList(subjectsRes['data']);
  });

  await _fetchExams(showLoader: true);
  } catch (e) {
  debugPrint('_loadInitialData error: $e');
  if (!mounted) return;
  await _fetchExams(showLoader: true);
  }
  }

  Future<void> _fetchExams({bool showLoader = true}) async {
  if (showLoader) {
  setState(() {
  _isLoading = true;
  _errorMessage = null;
  });
  }

  try {
  final Map<String, dynamic> response = await _adminService.getExams(
  classId: _filterClassId,
  divisionId: _filterDivisionId,
  teacherId: _filterTeacherId,
  conductDate: _filterDate != null ? _formatYmd(_filterDate!) : null,
  );
  if (!mounted) return;

  final List rows = _toMapList(response['data']);
  final String msg = (response['message'] ?? '').toString().trim();

  setState(() {
  _exams = rows;
  if (showLoader) _isLoading = false;
  if (rows.isEmpty) {
  _errorMessage = msg.isNotEmpty ? msg : 'No exams found.';
  } else {
  _errorMessage = null;
  }
  });
  } catch (e) {
  debugPrint('_fetchExams error: $e');
  if (!mounted) return;
  setState(() {
  _exams = const [];
  if (showLoader) _isLoading = false;
  _errorMessage = 'Failed to load exams.';
  });
  }
  }

  String _subjectNameForExam(Map<String, dynamic> exam) {
  final String nested =
  (_nestedMap(exam, 'subject')['name'] ?? '').toString().trim();
  if (nested.isNotEmpty) return nested;
  final int id = _toInt(exam['subject_id']);
  final match = _subjects.where((s) => _toInt(s['id']) == id);
  return match.isNotEmpty
  ? (match.first['name'] ?? 'Subject #$id').toString()
      : 'Subject #$id';
  }

  List get _filteredExams {
  final String q = _searchQuery.trim().toLowerCase();
  if (q.isEmpty) return _exams;
  return _exams.where((e) {
  final String name = (e['name'] ?? '').toString().toLowerCase();
  final String desc = (e['description'] ?? '').toString().toLowerCase();
  final String subject = _subjectNameForExam(e).toLowerCase();
  return name.contains(q) || desc.contains(q) || subject.contains(q);
  }).toList();
  }

  Future<void> _onAddExam() async {
  final Map<String, dynamic>? values = await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => _ExamFormDialog(
  title: 'Add Exam',
  classes: _classes,
  divisions: _divisions,
  teachers: _teachers,
  students: _students,
  subjects: _subjects,
  initialClassId: _filterClassId,
  initialDivisionId: _filterDivisionId,
  initialTeacherId: _filterTeacherId,
  initialConductDate: _filterDate ?? DateTime.now(),
  ),
  );
  if (values == null || !mounted) return;

  setState(() => _isLoading = true);
  try {
  final Map<String, dynamic> response = await _adminService.addExam(
  name: values['name'].toString(),
  description: values['description'].toString(),
  classId: values['class_id'] as int,
  divisionId: values['division_id'] as int,
  studentId: values['student_id'] as int,
  teacherId: values['teacher_id'] as int,
  totalMark: values['total_mark'] as int,
  subjectId: values['subject_id'] as int,
  conductDate: values['conduct_date'].toString(),
  );
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  await _fetchExams(showLoader: true);
  if (!mounted) return;
  _showSnack(msg.isNotEmpty ? msg : 'Exam added successfully.');
  } else {
  setState(() => _isLoading = false);
  _showSnack(msg.isNotEmpty ? msg : 'Failed to add exam.');
  }
  } catch (e) {
  debugPrint('_onAddExam error: $e');
  if (!mounted) return;
  setState(() => _isLoading = false);
  _showSnack('Error adding exam.');
  }
  }

  Future<void> _onEditExam(Map<String, dynamic> exam) async {
  final int id = _toInt(exam['id']);
  if (id <= 0 || _busyExamIds.contains(id)) return;

  final DateTime parsedDate =
  DateTime.tryParse((exam['conduct_date'] ?? '').toString()) ??
  DateTime.now();

  final Map<String, dynamic>? values = await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => _ExamFormDialog(
  title: 'Edit Exam',
  classes: _classes,
  divisions: _divisions,
  teachers: _teachers,
  students: _students,
  subjects: _subjects,
  initialName: (exam['name'] ?? '').toString(),
  initialDescription: (exam['description'] ?? '').toString(),
  initialClassId: _toInt(exam['class_id']),
  initialDivisionId: _toInt(exam['division_id']),
  initialStudentId: _toInt(exam['student_id']),
  initialTeacherId: _toInt(exam['teacher_id']),
  initialSubjectId: _toInt(exam['subject_id'], fallback: 1),
  initialTotalMark: _toInt(exam['total_mark'], fallback: 100),
  initialConductDate: parsedDate,
  ),
  );
  if (values == null || !mounted) return;

  setState(() => _busyExamIds.add(id));
  try {
  final Map<String, dynamic> response = await _adminService.updateExam(
  examId: id,
  name: values['name'].toString(),
  description: values['description'].toString(),
  classId: values['class_id'] as int,
  divisionId: values['division_id'] as int,
  studentId: values['student_id'] as int,
  teacherId: values['teacher_id'] as int,
  totalMark: values['total_mark'] as int,
  subjectId: values['subject_id'] as int,
  conductDate: values['conduct_date'].toString(),
  );
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  await _fetchExams(showLoader: false);
  if (!mounted) return;
  _showSnack(msg.isNotEmpty ? msg : 'Exam updated successfully.');
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to update exam.');
  }
  } catch (e) {
  debugPrint('_onEditExam error: $e');
  if (mounted) _showSnack('Error updating exam.');
  } finally {
  if (mounted) setState(() => _busyExamIds.remove(id));
  }
  }

  Future<void> _onDeleteExam(Map<String, dynamic> exam) async {
  final int id = _toInt(exam['id']);
  if (id <= 0 || _busyExamIds.contains(id)) return;

  final String name = (exam['name'] ?? 'Exam').toString();
  final bool? confirmed = await showDialog<bool>(
  context: context,
  builder: (ctx) => AlertDialog(
  title: const Text('Delete Exam'),
  content: Text('Delete "$name"?'),
  actions: [
  TextButton(
  onPressed: () => Navigator.of(ctx).pop(false),
  child: const Text('Cancel'),
  ),
  FilledButton(
  style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
  onPressed: () => Navigator.of(ctx).pop(true),
  child: const Text('Delete'),
  ),
  ],
  ),
  );
  if (confirmed != true || !mounted) return;

  setState(() => _busyExamIds.add(id));
  try {
  final Map<String, dynamic> response =
  await _adminService.deleteExam(examId: id);
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  setState(() {
  _exams = _exams.where((e) => _toInt(e['id']) != id).toList();
  if (_exams.isEmpty) {
  _errorMessage = 'No exams found.';
  }
  });
  _showSnack(msg.isNotEmpty ? msg : 'Exam deleted successfully.');
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to delete exam.');
  }
  } catch (e) {
  debugPrint('_onDeleteExam error: $e');
  if (mounted) _showSnack('Error deleting exam.');
  } finally {
  if (mounted) setState(() => _busyExamIds.remove(id));
  }
  }

  Future<void> _pickFilterDate() async {
  final DateTime? picked = await showDatePicker(
  context: context,
  initialDate: _filterDate ?? DateTime.now(),
  firstDate: DateTime(2020),
  lastDate: DateTime(2035),
  );
  if (picked == null || !mounted) return;
  setState(() => _filterDate = picked);
  await _fetchExams(showLoader: true);
  }

  void _clearFilters() {
  setState(() {
  _filterClassId = null;
  _filterDivisionId = null;
  _filterTeacherId = null;
  _filterDate = null;
  _searchQuery = '';
  });
  _fetchExams(showLoader: true);
  }

  void _showSnack(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text(message)),
  );
  }

  @override
  Widget build(BuildContext context) {
  final List visibleExams = _filteredExams;
  final List divisionOptions = _filterClassId == null
  ? _divisions
      : _divisions
      .where((d) => _toInt(d['class_id']) == _filterClassId)
      .toList();

  return Scaffold(
  appBar: AppBar(
  title: const Text('Exams'),
  actions: [
  FilledButton.tonalIcon(
  onPressed: _isLoading ? null : _onAddExam,
  icon: const Icon(Icons.add, size: 18),
  label: const Text('Add'),
  ),
  const SizedBox(width: 4),
  IconButton(
  tooltip: 'Refresh',
  onPressed: _isLoading ? null : () => _fetchExams(showLoader: true),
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
  TextField(
  decoration: const InputDecoration(
  hintText: 'Search exam name, subject, or description',
  prefixIcon: Icon(Icons.search),
  border: OutlineInputBorder(),
  isDense: true,
  ),
  onChanged: (value) => setState(() => _searchQuery = value),
  ),
  const SizedBox(height: 10),
  Row(
  children: [
  Expanded(
  child: DropdownButtonFormField<int?>(
  value: _classes
      .any((c) => _toInt(c['id']) == _filterClassId)
  ? _filterClassId
      : null,
  decoration: const InputDecoration(
  labelText: 'Class',
  border: OutlineInputBorder(),
  isDense: true,
  ),
  items: [
  const DropdownMenuItem<int?>(
  value: null,
  child: Text('All Classes'),
  ),
  ..._classes.map(
  (c) => DropdownMenuItem<int?>(
  value: _toInt(c['id']),
  child: Text((c['name'] ?? 'Class').toString()),
  ),
  ),
  ],
  onChanged: _isLoading
  ? null
      : (val) async {
  setState(() {
  _filterClassId = val;
  _filterDivisionId = null;
  });
  await _fetchExams(showLoader: true);
  },
  ),
  ),
  const SizedBox(width: 8),
  Expanded(
  child: DropdownButtonFormField<int?>(
  value: divisionOptions.any(
  (d) => _toInt(d['id']) == _filterDivisionId,
  )
  ? _filterDivisionId
      : null,
  decoration: const InputDecoration(
  labelText: 'Division',
  border: OutlineInputBorder(),
  isDense: true,
  ),
  items: [
  const DropdownMenuItem<int?>(
  value: null,
  child: Text('All Divisions'),
  ),
  ...divisionOptions.map(
  (d) => DropdownMenuItem<int?>(
  value: _toInt(d['id']),
  child: Text((d['name'] ?? 'Div').toString()),
  ),
  ),
  ],
  onChanged: _isLoading
  ? null
      : (val) async {
  setState(() => _filterDivisionId = val);
  await _fetchExams(showLoader: true);
  },
  ),
  ),
  ],
  ),
  const SizedBox(height: 8),
  Row(
  children: [
  Expanded(
  child: DropdownButtonFormField<int?>(
  value: _teachers.any(
  (t) => _toInt(t['id']) == _filterTeacherId,
  )
  ? _filterTeacherId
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
  child: Text((t['name'] ?? 'Teacher').toString()),
  ),
  ),
  ],
  onChanged: _isLoading
  ? null
      : (val) async {
  setState(() => _filterTeacherId = val);
  await _fetchExams(showLoader: true);
  },
  ),
  ),
  const SizedBox(width: 8),
  OutlinedButton.icon(
  onPressed: _isLoading ? null : _pickFilterDate,
  icon: const Icon(Icons.calendar_today, size: 16),
  label: Text(
  _filterDate == null
  ? 'Date'
      : _formatYmd(_filterDate!),
  ),
  ),
  if (_filterClassId != null ||
  _filterDivisionId != null ||
  _filterTeacherId != null ||
  _filterDate != null ||
  _searchQuery.isNotEmpty)
  IconButton(
  tooltip: 'Clear Filters',
  onPressed: _isLoading ? null : _clearFilters,
  icon: const Icon(Icons.filter_alt_off),
  ),
  ],
  ),
  ],
  ),
  ),
  Expanded(
  child: _isLoading
  ? const Center(child: CircularProgressIndicator())
      : visibleExams.isEmpty
  ? Center(
  child: Padding(
  padding: const EdgeInsets.all(24),
  child: Text(
  _errorMessage ?? 'No exams found.',
  textAlign: TextAlign.center,
  style: const TextStyle(color: Colors.grey),
  ),
  ),
  )
      : ListView.separated(
  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
  itemCount: visibleExams.length,
  separatorBuilder: (_, __) => const SizedBox(height: 8),
  itemBuilder: (context, index) {
  final exam = visibleExams[index];
  final int id = _toInt(exam['id']);
  final bool isBusy = _busyExamIds.contains(id);
  final String name =
  (exam['name'] ?? 'Exam').toString().trim();
  final String desc =
  (exam['description'] ?? '').toString().trim();
  final String date =
  (exam['conduct_date'] ?? '').toString();
  final int totalMark =
  _toInt(exam['total_mark'], fallback: 100);
  final String subjectName = _subjectNameForExam(exam);

  return Card(
  child: ListTile(
  leading: CircleAvatar(
  backgroundColor:
  Colors.orange.withValues(alpha: 0.14),
  child: const Icon(
  Icons.assignment_outlined,
  color: Colors.orange,
  ),
  ),
  title: Text(
  name,
  style: const TextStyle(
  fontWeight: FontWeight.w600,
  ),
  ),
  subtitle: Text(
  'Subject: $subjectName'
  '${date.isNotEmpty ? ' • $date' : ''}'
  ' • Marks: $totalMark'
  '${desc.isNotEmpty ? '\n$desc' : ''}',
  ),
  isThreeLine: desc.isNotEmpty,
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
  icon: const Icon(
  Icons.edit_outlined,
  color: Colors.blue,
  ),
  onPressed: () => _onEditExam(exam),
  ),
  IconButton(
  tooltip: 'Delete',
  icon: const Icon(
  Icons.delete_outline,
  color: Colors.redAccent,
  ),
  onPressed: () => _onDeleteExam(exam),
  ),
  ],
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

class _ExamFormDialog extends StatefulWidget {
  final String title;
  final List classes;
  final List divisions;
  final List teachers;
  final List students;
  final List subjects;
  final String initialName;
  final String initialDescription;
  final int? initialClassId;
  final int? initialDivisionId;
  final int initialStudentId;
  final int? initialTeacherId;
  final int initialSubjectId;
  final int initialTotalMark;
  final DateTime initialConductDate;

  const _ExamFormDialog({
    required this.title,
    required this.classes,
    required this.divisions,
    required this.teachers,
    required this.students,
    this.subjects = const [],
    this.initialName = '',
    this.initialDescription = '',
    this.initialClassId,
    this.initialDivisionId,
    this.initialStudentId = 0,
    this.initialTeacherId,
    this.initialSubjectId = 1,
    this.initialTotalMark = 100,
    required this.initialConductDate,
  });

  @override
  State<_ExamFormDialog> createState() => _ExamFormDialogState();
}

class _ExamFormDialogState extends State<_ExamFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _subjectIdController;
  late final TextEditingController _totalMarkController;

  int? _classId;
  int? _divisionId;
  int? _teacherId;
  int? _subjectId;
  int _studentId = 0;
  late DateTime _conductDate;

  int _toInt(dynamic raw, {int fallback = 0}) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.tryParse((raw ?? '').toString()) ?? fallback;
  }

  String _formatYmd(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  List get _divisionsForClass {
    if (_classId == null) return widget.divisions;
    final matching = widget.divisions
        .where((d) => _toInt(d['class_id']) == _classId)
        .toList();
    return matching.isNotEmpty ? matching : widget.divisions;
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _descController = TextEditingController(text: widget.initialDescription);
    _subjectIdController =
        TextEditingController(text: widget.initialSubjectId.toString());
    _totalMarkController =
        TextEditingController(text: widget.initialTotalMark.toString());
    _conductDate = widget.initialConductDate;
    _studentId = widget.initialStudentId;

    final classIds = widget.classes.map((c) => _toInt(c['id'])).toSet();
    _classId =
    (widget.initialClassId != null && classIds.contains(widget.initialClassId))
        ? widget.initialClassId
        : (widget.classes.isNotEmpty
        ? _toInt(widget.classes.first['id'])
        : 1);

    final divIds = _divisionsForClass.map((d) => _toInt(d['id'])).toSet();
    _divisionId = (widget.initialDivisionId != null &&
        divIds.contains(widget.initialDivisionId))
        ? widget.initialDivisionId
        : (_divisionsForClass.isNotEmpty
        ? _toInt(_divisionsForClass.first['id'])
        : 1);

    final teacherIds = widget.teachers.map((t) => _toInt(t['id'])).toSet();
    _teacherId = (widget.initialTeacherId != null &&
        teacherIds.contains(widget.initialTeacherId))
        ? widget.initialTeacherId
        : (widget.teachers.isNotEmpty
        ? _toInt(widget.teachers.first['id'])
        : 1);

    final subjectIds = widget.subjects.map((s) => _toInt(s['id'])).toSet();
    if (subjectIds.contains(widget.initialSubjectId)) {
      _subjectId = widget.initialSubjectId;
    } else if (widget.subjects.isNotEmpty) {
      _subjectId = _toInt(widget.subjects.first['id']);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _subjectIdController.dispose();
    _totalMarkController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _conductDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null || !mounted) return;
    setState(() => _conductDate = picked);
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final int subjectId = widget.subjects.isNotEmpty
        ? (_subjectId ?? 1)
        : (int.tryParse(_subjectIdController.text.trim()) ?? 1);
    final int totalMark = int.tryParse(_totalMarkController.text.trim()) ?? 100;
    final String desc = _descController.text.trim().isEmpty
        ? _nameController.text.trim()
        : _descController.text.trim();

    Navigator.of(context).pop({
      'name': _nameController.text.trim(),
      'description': desc,
      'class_id': _classId ?? 1,
      'division_id': _divisionId ?? 1,
      'student_id': _studentId,
      'teacher_id': _teacherId ?? 1,
      'subject_id': subjectId,
      'total_mark': totalMark,
      'conduct_date': _formatYmd(_conductDate),
    });
  }

  @override
  Widget build(BuildContext context) {
    final divisions = _divisionsForClass;

    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Exam Name',
                  hintText: 'e.g. quarterly exam',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Enter exam name' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              if (widget.classes.isNotEmpty)
                DropdownButtonFormField<int>(
                  value: widget.classes.any((c) => _toInt(c['id']) == _classId)
                      ? _classId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Class',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.classes
                      .map(
                        (c) => DropdownMenuItem<int>(
                      value: _toInt(c['id']),
                      child: Text((c['name'] ?? 'Class').toString()),
                    ),
                  )
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _classId = val;
                      final nextDivs = _divisionsForClass;
                      _divisionId = nextDivs.isNotEmpty
                          ? _toInt(nextDivs.first['id'])
                          : null;
                    });
                  },
                ),
              const SizedBox(height: 10),
              if (divisions.isNotEmpty)
                DropdownButtonFormField<int>(
                  value: divisions.any((d) => _toInt(d['id']) == _divisionId)
                      ? _divisionId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Division',
                    border: OutlineInputBorder(),
                  ),
                  items: divisions
                      .map(
                        (d) => DropdownMenuItem<int>(
                      value: _toInt(d['id']),
                      child: Text((d['name'] ?? 'Div').toString()),
                    ),
                  )
                      .toList(),
                  onChanged: (val) => setState(() => _divisionId = val),
                ),
              const SizedBox(height: 10),
              if (widget.teachers.isNotEmpty)
                DropdownButtonFormField<int>(
                  value:
                  widget.teachers.any((t) => _toInt(t['id']) == _teacherId)
                      ? _teacherId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Teacher',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.teachers
                      .map(
                        (t) => DropdownMenuItem<int>(
                      value: _toInt(t['id']),
                      child: Text((t['name'] ?? 'Teacher').toString()),
                    ),
                  )
                      .toList(),
                  onChanged: (val) => setState(() => _teacherId = val),
                ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                value: _studentId == 0 ||
                    widget.students.any((s) => _toInt(s['id']) == _studentId)
                    ? _studentId
                    : 0,
                decoration: const InputDecoration(
                  labelText: 'Student Scope',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<int>(
                    value: 0,
                    child: Text('All Students (0)'),
                  ),
                  ...widget.students.map(
                        (s) => DropdownMenuItem<int>(
                      value: _toInt(s['id']),
                      child: Text((s['name'] ?? 'Student').toString()),
                    ),
                  ),
                ],
                onChanged: (val) => setState(() => _studentId = val ?? 0),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: widget.subjects.isNotEmpty
                        ? DropdownButtonFormField<int>(
                      value: widget.subjects
                          .any((s) => _toInt(s['id']) == _subjectId)
                          ? _subjectId
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Subject',
                        border: OutlineInputBorder(),
                      ),
                      items: widget.subjects
                          .map(
                            (s) => DropdownMenuItem<int>(
                          value: _toInt(s['id']),
                          child: Text(
                            (s['name'] ?? 'Subject').toString(),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                          .toList(),
                      onChanged: (val) =>
                          setState(() => _subjectId = val),
                      validator: (v) =>
                      v == null ? 'Select subject' : null,
                    )
                        : TextFormField(
                      controller: _subjectIdController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Subject ID',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        if (n == null || n <= 0) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _totalMarkController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Total Mark',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        if (n == null || n <= 0) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Conduct Date',
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(_formatYmd(_conductDate)),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}