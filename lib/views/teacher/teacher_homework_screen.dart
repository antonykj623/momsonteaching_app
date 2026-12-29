import 'dart:io';


import 'package:flutter/material.dart';

import '../../data/services/TeacherService.dart';
// import 'package:file_picker/file_picker.dart';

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

class TeacherHomeworkScreen extends StatefulWidget {
  final TeacherService? teacherService;

  const TeacherHomeworkScreen({
    super.key,
    this.teacherService,
  });

  @override
  State<TeacherHomeworkScreen> createState() => _TeacherHomeworkScreenState();
}

class _TeacherHomeworkScreenState extends State<TeacherHomeworkScreen> {
  static const Color _navy = Color(0xFF141E46);

  late final TeacherService _teacherService;

  int? _teacherId;
  List<_AssignedClassOption> _assignedClasses = const [];
  String? _filterAssignmentKey;
  int? _filterCompletionStatus; // null | 1 | 0
  String _searchQuery = '';

  bool _isLoading = false;
  String? _errorMessage;
  List _homeworks = const [];
  final Set<int> _busyIds = <int>{};

  @override
  void initState() {
  super.initState();
  _teacherService = widget.teacherService ?? TeacherService();

  WidgetsBinding.instance.addPostFrameCallback((_) {
  if (mounted) {
  _bootstrap();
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

  Future<void> _bootstrap() async {
  final int? teacherId = await _teacherService.getStoredTeacherId();
  if (!mounted) return;
  setState(() => _teacherId = teacherId);

  final Map<String, dynamic> assignedRes =
  await _teacherService.getAssignedClasses(teacherId: teacherId);
  if (!mounted) return;

  final rows = _toMapList(assignedRes['data']);
  final List <_AssignedClassOption> options = [];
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

  setState(() => _assignedClasses = options);
  await _fetchHomeworks(showLoader: true);
  }

  Future<void> _fetchHomeworks({bool showLoader = true}) async {
  if (showLoader) {
  setState(() {
  _isLoading = true;
  _errorMessage = null;
  });
  }

  _AssignedClassOption? selected;
  if (_filterAssignmentKey != null) {
  for (final opt in _assignedClasses) {
  if (opt.key == _filterAssignmentKey) {
  selected = opt;
  break;
  }
  }
  }

  try {
  final Map<String, dynamic> response = await _teacherService.getHomeworks(
  teacherId: _teacherId,
  classId: selected?.classId,
  divisionId: selected?.divisionId,
  completionStatus: _filterCompletionStatus,
  );
  if (!mounted) return;

  final List rows = _toMapList(response['data']);
  final List teacherRows = _teacherId == null
  ? rows
      : rows.where((r) {
  final int rowTeacherId = _toInt(r['teacher_id']);
  return rowTeacherId == 0 || rowTeacherId == _teacherId;
  }).toList();

  final String msg = (response['message'] ?? '').toString().trim();
  setState(() {
  _homeworks = teacherRows.isNotEmpty || _teacherId == null
  ? (teacherRows.isNotEmpty ? teacherRows : rows)
      : const [];
  if (showLoader) _isLoading = false;
  if (_homeworks.isEmpty) {
  _errorMessage = msg.isNotEmpty ? msg : 'No homework found.';
  } else {
  _errorMessage = null;
  }
  });
  } catch (e) {
  debugPrint('_fetchHomeworks error: $e');
  if (!mounted) return;
  setState(() {
  _homeworks = const [];
  if (showLoader) _isLoading = false;
  _errorMessage = 'Failed to load homework.';
  });
  }
  }

  List get _visibleHomeworks {
  final String q = _searchQuery.trim().toLowerCase();
  if (q.isEmpty) return _homeworks;
  return _homeworks.where((hw) {
  final title = (hw['title'] ?? '').toString().toLowerCase();
  final desc = (hw['description'] ?? '').toString().toLowerCase();
  final remarks = (hw['remarks'] ?? '').toString().toLowerCase();
  return title.contains(q) || desc.contains(q) || remarks.contains(q);
  }).toList();
  }

  Future<void> _onAddHomework() async {
  final result = await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => _HomeworkFormDialog(
  title: 'Add Homework',
  assignedClasses: _assignedClasses,
  defaultTeacherId: _teacherId ?? 0,
  ),
  );
  if (result == null || !mounted) return;

  setState(() => _isLoading = true);
  try {
  final response = await _teacherService.addHomework(
  title: result['title'].toString(),
  description: result['description'].toString(),
  classId: result['class_id'] as int,
  divisionId: result['division_id'] as int,
  teacherId: result['teacher_id'] as int,
  studentId: result['student_id'] as int,
  completionStatus: result['completion_status'] as int,
  remarks: result['remarks'].toString(),
  file: result['file'] as File?,
  );
  if (!mounted) return;

  final ok = _isSuccess(response['success']);
  final msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  await _fetchHomeworks(showLoader: true);
  if (!mounted) return;
  _showSnack(msg.isNotEmpty ? msg : 'Homework added successfully.');
  } else {
  setState(() => _isLoading = false);
  _showSnack(msg.isNotEmpty ? msg : 'Failed to add homework.');
  }
  } finally {
  if (mounted && _isLoading) setState(() => _isLoading = false);
  }
  }

  Future<void> _onEditHomework(Map<String, dynamic> hw) async {
  final int id = _toInt(hw['id']);
  if (id <= 0 || _busyIds.contains(id)) return;

  final result = await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => _HomeworkFormDialog(
  title: 'Edit Homework',
  assignedClasses: _assignedClasses,
  defaultTeacherId: _toInt(hw['teacher_id'], fallback: _teacherId ?? 0),
  initialTitle: (hw['title'] ?? '').toString(),
  initialDescription: (hw['description'] ?? '').toString(),
  initialClassId: _toInt(hw['class_id'], fallback: 1),
  initialDivisionId: _toInt(hw['division_id'], fallback: 1),
  initialStudentId: _toInt(hw['student_id']),
  initialCompletionStatus: _toInt(hw['completion_status']) == 1,
  initialRemarks: (hw['remarks'] ?? '').toString(),
  existingFilePath: (hw['file'] ?? '').toString(),
  ),
  );
  if (result == null || !mounted) return;

  setState(() => _busyIds.add(id));
  try {
  final response = await _teacherService.updateHomework(
  homeworkId: id,
  title: result['title'].toString(),
  description: result['description'].toString(),
  classId: result['class_id'] as int,
  divisionId: result['division_id'] as int,
  teacherId: result['teacher_id'] as int,
  studentId: result['student_id'] as int,
  completionStatus: result['completion_status'] as int,
  remarks: result['remarks'].toString(),
  file: result['file'] as File?,
  );
  if (!mounted) return;

  final ok = _isSuccess(response['success']);
  final msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  await _fetchHomeworks(showLoader: false);
  if (!mounted) return;
  _showSnack(msg.isNotEmpty ? msg : 'Homework updated successfully.');
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to update homework.');
  }
  } finally {
  if (mounted) setState(() => _busyIds.remove(id));
  }
  }

  Future<void> _onDeleteHomework(Map<String, dynamic> hw) async {
  final int id = _toInt(hw['id']);
  if (id <= 0 || _busyIds.contains(id)) return;

  final String title = (hw['title'] ?? 'Homework').toString();
  final bool? confirmed = await showDialog<bool>(
  context: context,
  builder: (ctx) => AlertDialog(
  title: const Text('Delete Homework'),
  content: Text('Delete "$title"?'),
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
  final response = await _teacherService.deleteHomework(homeworkId: id);
  if (!mounted) return;

  final ok = _isSuccess(response['success']);
  final msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  setState(() {
  _homeworks = _homeworks.where((h) => _toInt(h['id']) != id).toList();
  if (_homeworks.isEmpty) {
  _errorMessage = 'No homework found.';
  }
  });
  _showSnack(msg.isNotEmpty ? msg : 'Homework deleted successfully.');
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to delete homework.');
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
  final items = _visibleHomeworks;

  return Scaffold(
  appBar: AppBar(
  backgroundColor: _navy,
  foregroundColor: Colors.white,
  title: const Text('Homework', style: TextStyle(color: Colors.white)),
  actions: [
  IconButton(
  tooltip: 'Add Homework',
  icon: const Icon(Icons.add, color: Colors.white),
  onPressed: _isLoading ? null : _onAddHomework,
  ),
  IconButton(
  tooltip: 'Refresh',
  icon: const Icon(Icons.refresh, color: Colors.white),
  onPressed: _isLoading ? null : () => _fetchHomeworks(showLoader: true),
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
  hintText: 'Search title, description, or remarks',
  prefixIcon: Icon(Icons.search),
  border: OutlineInputBorder(),
  isDense: true,
  ),
  onChanged: (v) => setState(() => _searchQuery = v),
  ),
  const SizedBox(height: 8),
  Row(
  children: [
  Expanded(
  child: DropdownButtonFormField<String?>(
  value: _filterAssignmentKey,
  decoration: const InputDecoration(
  labelText: 'Class & Division',
  border: OutlineInputBorder(),
  isDense: true,
  ),
  items: [
  const DropdownMenuItem<String?>(
  value: null,
  child: Text('All Assigned'),
  ),
  ..._assignedClasses.map(
  (opt) => DropdownMenuItem<String?>(
  value: opt.key,
  child: Text(opt.label),
  ),
  ),
  ],
  onChanged: (val) async {
  setState(() => _filterAssignmentKey = val);
  await _fetchHomeworks(showLoader: true);
  },
  ),
  ),
  const SizedBox(width: 8),
  Expanded(
  child: DropdownButtonFormField<int?>(
  value: _filterCompletionStatus,
  decoration: const InputDecoration(
  labelText: 'Status',
  border: OutlineInputBorder(),
  isDense: true,
  ),
  items: const [
  DropdownMenuItem<int?>(value: null, child: Text('All')),
  DropdownMenuItem<int?>(
  value: 1,
  child: Text('Completed'),
  ),
  DropdownMenuItem<int?>(
  value: 0,
  child: Text('Pending'),
  ),
  ],
  onChanged: (val) async {
  setState(() => _filterCompletionStatus = val);
  await _fetchHomeworks(showLoader: true);
  },
  ),
  ),
  ],
  ),
  ],
  ),
  ),
  Expanded(
  child: _isLoading
  ? const Center(child: CircularProgressIndicator())
      : items.isEmpty
  ? Center(
  child: Text(
  _errorMessage ?? 'No homework found.',
  style: const TextStyle(color: Colors.grey),
  ),
  )
      : ListView.separated(
  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
  itemCount: items.length,
  separatorBuilder: (_, __) => const SizedBox(height: 8),
  itemBuilder: (context, index) {
  final hw = items[index];
  final int id = _toInt(hw['id']);
  final bool isBusy = _busyIds.contains(id);
  final schoolClass = _nestedMap(hw, 'school_class');
  final division = _nestedMap(hw, 'division');

  final String className =
  (schoolClass['name'] ?? 'Class ${hw['class_id']}')
      .toString();
  final String divName =
  (division['name'] ?? 'Div ${hw['division_id']}')
      .toString();
  final bool isCompleted =
  _toInt(hw['completion_status']) == 1;
  final String desc =
  (hw['description'] ?? '').toString().trim();
  final String remarks =
  (hw['remarks'] ?? '').toString().trim();
  final String file =
  (hw['file'] ?? '').toString().trim();

  return Card(
  child: ListTile(
  title: Text(
  (hw['title'] ?? 'Homework').toString(),
  style: const TextStyle(
  fontWeight: FontWeight.w600,
  ),
  ),
  subtitle: Text(
  '$className • Div $divName • '
  '${isCompleted ? 'Completed' : 'Pending'}'
  '${desc.isNotEmpty ? '\n$desc' : ''}'
  '${remarks.isNotEmpty ? '\nRemarks: $remarks' : ''}'
  '${file.isNotEmpty ? '\nFile: $file' : ''}',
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
  icon: const Icon(
  Icons.edit_outlined,
  color: Colors.blue,
  ),
  onPressed: () => _onEditHomework(hw),
  ),
  IconButton(
  tooltip: 'Delete',
  icon: const Icon(
  Icons.delete_outline,
  color: Colors.redAccent,
  ),
  onPressed: () => _onDeleteHomework(hw),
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

class _HomeworkFormDialog extends StatefulWidget {
  final String title;
  final List<_AssignedClassOption> assignedClasses;
  final int defaultTeacherId;
  final String initialTitle;
  final String initialDescription;
  final int initialClassId;
  final int initialDivisionId;
  final int initialStudentId;
  final bool initialCompletionStatus;
  final String initialRemarks;
  final String existingFilePath;

  const _HomeworkFormDialog({
    required this.title,
    required this.assignedClasses,
    required this.defaultTeacherId,
    this.initialTitle = '',
    this.initialDescription = '',
    this.initialClassId = 1,
    this.initialDivisionId = 1,
    this.initialStudentId = 0,
    this.initialCompletionStatus = false,
    this.initialRemarks = '',
    this.existingFilePath = '',
  });

  @override
  State<_HomeworkFormDialog> createState() => _HomeworkFormDialogState();
}

class _HomeworkFormDialogState extends State<_HomeworkFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _remarksCtrl;
  late final TextEditingController _studentIdCtrl;

  late int _classId;
  late int _divisionId;
  late bool _completed;
  File? _pickedFile;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.initialTitle);
    _descCtrl = TextEditingController(text: widget.initialDescription);
    _remarksCtrl = TextEditingController(text: widget.initialRemarks);
    _studentIdCtrl = TextEditingController(
      text: widget.initialStudentId.toString(),
    );

    if (widget.assignedClasses.isNotEmpty) {
      final match = widget.assignedClasses.where(
            (c) =>
        c.classId == widget.initialClassId &&
            c.divisionId == widget.initialDivisionId,
      );
      final chosen = match.isNotEmpty ? match.first : widget.assignedClasses.first;
      _classId = chosen.classId;
      _divisionId = chosen.divisionId;
    } else {
      _classId = widget.initialClassId;
      _divisionId = widget.initialDivisionId;
    }
    _completed = widget.initialCompletionStatus;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _remarksCtrl.dispose();
    _studentIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    // final FilePickerResult? result = await FilePicker.platform.pickFiles(
    //   type: FileType.any,
    // );
    // final String? path = result?.files.single.path;
    // if (path != null && mounted) {
    //   setState(() => _pickedFile = File(path));
    // }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop({
      'title': _titleCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'class_id': _classId,
      'division_id': _divisionId,
      'teacher_id': widget.defaultTeacherId,
      'student_id': int.tryParse(_studentIdCtrl.text.trim()) ?? 0,
      'completion_status': _completed ? 1 : 0,
      'remarks': _remarksCtrl.text.trim(),
      'file': _pickedFile,
    });
  }

  @override
  Widget build(BuildContext context) {
    final String? selectedKey = widget.assignedClasses.any(
          (c) => c.classId == _classId && c.divisionId == _divisionId,
    )
        ? '$_classId-$_divisionId'
        : null;

    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Enter title' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              if (widget.assignedClasses.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: selectedKey,
                  decoration: const InputDecoration(
                    labelText: 'Assigned Class & Division',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.assignedClasses
                      .map(
                        (opt) => DropdownMenuItem<String>(
                      value: opt.key,
                      child: Text(opt.label),
                    ),
                  )
                      .toList(),
                  onChanged: (key) {
                    if (key == null) return;
                    final opt = widget.assignedClasses.firstWhere(
                          (c) => c.key == key,
                    );
                    setState(() {
                      _classId = opt.classId;
                      _divisionId = opt.divisionId;
                    });
                  },
                ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _studentIdCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Student ID (0 for whole class)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _remarksCtrl,
                decoration: const InputDecoration(
                  labelText: 'Remarks',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Completed'),
                value: _completed,
                onChanged: (val) => setState(() => _completed = val),
              ),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.attach_file),
                label: Text(
                  _pickedFile != null
                      ? _pickedFile!.path.split('/').last
                      : (widget.existingFilePath.isNotEmpty
                      ? 'Replace file (${widget.existingFilePath.split('/').last})'
                      : 'Attach File (Optional)'),
                  overflow: TextOverflow.ellipsis,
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
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}