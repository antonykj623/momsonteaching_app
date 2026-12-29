import 'package:flutter/material.dart';

import '../../data/admin_model/class_models_entity.dart';
import '../../data/services/AdminServices.dart';

class StudentsScreen extends StatefulWidget {
  final AdminService? adminService;

  const StudentsScreen({
    super.key,
    this.adminService,
  });

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  static const int _parentUserType = 4;

  late final AdminService _adminService;

  bool _isLoading = false;
  String? _errorMessage;

  List _students = const [];
  List _parents = const [];
  List _classes = const [];
  List _divisions = const [];

  String _searchQuery = '';
  int? _filterClassId;
  final Set<int> _busyStudentIds = <int>{};

  @override
  void initState() {
  super.initState();
  _adminService = widget.adminService ?? AdminService();

  WidgetsBinding.instance.addPostFrameCallback((_) {
  if (mounted) {
  _loadAllData();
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

  T? _safeRead<T>(dynamic target, T? Function(dynamic d) reader) {
  if (target == null) return null;
  try {
  return reader(target);
  } on NoSuchMethodError {
  return null;
  }
  }

  List _toMapList(dynamic raw) {
  if (raw is! List) return const [];
  final List result = [];
  for (final item in raw) {
  if (item is Map<String, dynamic>) {
  result.add(item);
  } else if (item is Map) {
  result.add(Map<String, dynamic>.from(item));
  }
  }
  return result;
  }

  Map<String, dynamic> _nestedMap(Map<String, dynamic> item, String key) {
  final dynamic raw = item[key];
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) return Map<String, dynamic>.from(raw);
  return const {};
  }

  Future<void> _loadAllData() async {
  setState(() {
  _isLoading = true;
  _errorMessage = null;
  });

  try {
  final results = await Future.wait([
  _adminService.getStudents(),
  _adminService.getUsersByType(userType: _parentUserType),
  _adminService.getSchoolClasses(),
  _adminService.getDivisions(),
  ]);

  if (!mounted) return;

  final Map<String, dynamic> studentsRes = results[0] as Map<String, dynamic>;
  final Map<String, dynamic> parentsRes = results[1] as Map<String, dynamic>;
  final ClassModelsEntity classesEntity = results[2] as ClassModelsEntity;
  final Map<String, dynamic> divisionsRes =
  results[3] as Map<String, dynamic>;

  final List students = _toMapList(studentsRes['data']);
  final List parents = _toMapList(parentsRes['data']);
  final List divisions =
  _toMapList(divisionsRes['data']);

  final List<dynamic> rawClasses =
  (_safeRead(classesEntity, (d) => d.data) as List<dynamic>?) ?? const [];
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
  _students = students;
  _parents = parents;
  _classes = classes;
  _divisions = divisions;
  _isLoading = false;
  if (students.isEmpty) {
  final String msg = (studentsRes['message'] ?? '').toString().trim();
  _errorMessage = msg.isNotEmpty ? msg : 'No students found.';
  }
  });
  } catch (e) {
  debugPrint('_loadAllData error: $e');
  if (!mounted) return;
  setState(() {
  _isLoading = false;
  _errorMessage = 'Failed to load students.';
  });
  }
  }

  int _studentClassId(Map<String, dynamic> student) {
  final int direct = _toInt(student['class']);
  if (direct > 0) return direct;
  return _toInt(_nestedMap(student, 'school_class')['id']);
  }

  int _studentDivisionId(Map<String, dynamic> student) {
  final int direct = _toInt(student['division']);
  if (direct > 0) return direct;
  return _toInt(_nestedMap(student, 'division_info')['id']);
  }

  int _studentParentId(Map<String, dynamic> student) {
  final int direct = _toInt(student['parent_id']);
  if (direct > 0) return direct;
  return _toInt(_nestedMap(student, 'parent_user')['id']);
  }

  String _studentClassName(Map<String, dynamic> student) {
  final String nested =
  (_nestedMap(student, 'school_class')['name'] ?? '').toString().trim();
  if (nested.isNotEmpty) return nested;
  final int classId = _studentClassId(student);
  final match = _classes.where((c) => _toInt(c['id']) == classId);
  return match.isNotEmpty
  ? (match.first['name'] ?? 'Class $classId').toString()
      : 'Class $classId';
  }

  String _studentDivisionName(Map<String, dynamic> student) {
  final String nested =
  (_nestedMap(student, 'division_info')['name'] ?? '').toString().trim();
  if (nested.isNotEmpty) return nested;
  final int divId = _studentDivisionId(student);
  final match = _divisions.where((d) => _toInt(d['id']) == divId);
  return match.isNotEmpty
  ? (match.first['name'] ?? 'Div $divId').toString()
      : 'Div $divId';
  }

  String _studentParentName(Map<String, dynamic> student) {
  final String nested =
  (_nestedMap(student, 'parent_user')['name'] ?? '').toString().trim();
  if (nested.isNotEmpty) return nested;
  final int parentId = _studentParentId(student);
  final match = _parents.where((p) => _toInt(p['id']) == parentId);
  return match.isNotEmpty
  ? (match.first['name'] ?? 'Parent #$parentId').toString()
      : 'Parent #$parentId';
  }

  bool _isActive(Map<String, dynamic> student) {
  final dynamic status = student['status'] ?? 1;
  if (status is bool) return status;
  if (status is num) return status != 0;
  final String normalized = status.toString().trim().toLowerCase();
  return normalized != '0' && normalized != 'inactive' && normalized != 'false';
  }

  List get _filteredStudents {
  final String q = _searchQuery.trim().toLowerCase();
  return _students.where((s) {
  if (_filterClassId != null && _studentClassId(s) != _filterClassId) {
  return false;
  }
  if (q.isEmpty) return true;
  final String name = (s['name'] ?? '').toString().toLowerCase();
  final String parent = _studentParentName(s).toLowerCase();
  final String cls = _studentClassName(s).toLowerCase();
  final String div = _studentDivisionName(s).toLowerCase();
  return name.contains(q) ||
  parent.contains(q) ||
  cls.contains(q) ||
  div.contains(q);
  }).toList();
  }

  Future<void> _onAddStudent() async {
  final Map<String, dynamic>? values = await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => _StudentFormDialog(
  title: 'Add Student',
  parents: _parents,
  classes: _classes,
  divisions: _divisions,
  initialClassId: _filterClassId,
  ),
  );
  if (values == null || !mounted) return;

  setState(() => _isLoading = true);
  try {
  final Map<String, dynamic> response = await _adminService.addStudent(
  name: values['name'].toString(),
  classId: values['class_id'] as int,
  divisionId: values['division_id'] as int,
  parentId: values['parent_id'] as int,
  status: values['status'] as int,
  );
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  await _loadAllData();
  if (!mounted) return;
  _showSnack(msg.isNotEmpty ? msg : 'Student added successfully.');
  } else {
  setState(() => _isLoading = false);
  _showSnack(msg.isNotEmpty ? msg : 'Failed to add student.');
  }
  } catch (e) {
  debugPrint('_onAddStudent error: $e');
  if (!mounted) return;
  setState(() => _isLoading = false);
  _showSnack('Error adding student.');
  }
  }

  Future<void> _onEditStudent(Map<String, dynamic> student) async {
  final int id = _toInt(student['id']);
  if (id <= 0 || _busyStudentIds.contains(id)) return;

  final Map<String, dynamic>? values = await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => _StudentFormDialog(
  title: 'Edit Student',
  parents: _parents,
  classes: _classes,
  divisions: _divisions,
  initialName: (student['name'] ?? '').toString(),
  initialParentId: _studentParentId(student),
  initialClassId: _studentClassId(student),
  initialDivisionId: _studentDivisionId(student),
  initialActive: _isActive(student),
  ),
  );
  if (values == null || !mounted) return;

  setState(() => _busyStudentIds.add(id));
  try {
  final Map<String, dynamic> response = await _adminService.updateStudent(
  studentId: id,
  name: values['name'].toString(),
  classId: values['class_id'] as int,
  divisionId: values['division_id'] as int,
  parentId: values['parent_id'] as int,
  status: values['status'] as int,
  );
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  await _loadAllData();
  if (!mounted) return;
  _showSnack(msg.isNotEmpty ? msg : 'Student updated successfully.');
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to update student.');
  }
  } catch (e) {
  debugPrint('_onEditStudent error: $e');
  if (mounted) _showSnack('Error updating student.');
  } finally {
  if (mounted) setState(() => _busyStudentIds.remove(id));
  }
  }

  Future<void> _onDeleteStudent(Map<String, dynamic> student) async {
  final int id = _toInt(student['id']);
  if (id <= 0 || _busyStudentIds.contains(id)) return;

  final String name = (student['name'] ?? 'Student').toString();
  final bool? confirmed = await showDialog<bool>(
  context: context,
  builder: (ctx) => AlertDialog(
  title: const Text('Delete Student'),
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

  setState(() => _busyStudentIds.add(id));
  try {
  final Map<String, dynamic> response =
  await _adminService.deleteStudent(studentId: id);
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  setState(() {
  _students = _students.where((s) => _toInt(s['id']) != id).toList();
  if (_students.isEmpty) {
  _errorMessage = 'No students found.';
  }
  });
  _showSnack(msg.isNotEmpty ? msg : 'Student deleted successfully.');
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to delete student.');
  }
  } catch (e) {
  debugPrint('_onDeleteStudent error: $e');
  if (mounted) _showSnack('Error deleting student.');
  } finally {
  if (mounted) setState(() => _busyStudentIds.remove(id));
  }
  }

  void _showSnack(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text(message)),
  );
  }

  @override
  Widget build(BuildContext context) {
  final List visibleStudents = _filteredStudents;

  return Scaffold(
  appBar: AppBar(
  title: const Text('Students'),
  actions: [
  FilledButton.tonalIcon(
  onPressed: _isLoading ? null : _onAddStudent,
  icon: const Icon(Icons.person_add, size: 18),
  label: const Text('Add'),
  ),
  const SizedBox(width: 4),
  IconButton(
  tooltip: 'Refresh',
  onPressed: _isLoading ? null : _loadAllData,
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
  hintText: 'Search student, parent, class, or division',
  prefixIcon: Icon(Icons.search),
  border: OutlineInputBorder(),
  isDense: true,
  ),
  onChanged: (value) => setState(() => _searchQuery = value),
  ),
  if (_classes.isNotEmpty) ...[
  const SizedBox(height: 10),
  DropdownButtonFormField<int?>(
  value: _filterClassId,
  decoration: const InputDecoration(
  labelText: 'Filter by Class',
  prefixIcon: Icon(Icons.filter_list),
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
      : (val) => setState(() => _filterClassId = val),
  ),
  ],
  ],
  ),
  ),
  Expanded(
  child: _isLoading
  ? const Center(child: CircularProgressIndicator())
      : visibleStudents.isEmpty
  ? Center(
  child: Padding(
  padding: const EdgeInsets.all(24),
  child: Text(
  _errorMessage ?? 'No students found.',
  textAlign: TextAlign.center,
  style: const TextStyle(color: Colors.grey),
  ),
  ),
  )
      : ListView.separated(
  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
  itemCount: visibleStudents.length,
  separatorBuilder: (_, __) => const SizedBox(height: 8),
  itemBuilder: (context, index) {
  final student = visibleStudents[index];
  final int id = _toInt(student['id']);
  final bool isBusy = _busyStudentIds.contains(id);
  final bool active = _isActive(student);
  final String name =
  (student['name'] ?? 'Unnamed Student')
      .toString()
      .trim();
  final String initial = name.isNotEmpty
  ? name[0].toUpperCase()
      : 'S';

  return Card(
  child: ListTile(
  leading: CircleAvatar(
  backgroundColor:
  Colors.deepPurple.withValues(alpha: 0.14),
  child: Text(
  initial,
  style: const TextStyle(
  color: Colors.deepPurple,
  fontWeight: FontWeight.bold,
  ),
  ),
  ),
  title: Text(
  name,
  style: const TextStyle(
  fontWeight: FontWeight.w600,
  ),
  ),
  subtitle: Text(
  '${_studentClassName(student)} • Div ${_studentDivisionName(student)}\n'
  'Parent: ${_studentParentName(student)} • ${active ? 'Active' : 'Inactive'}',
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
  onPressed: () =>
  _onEditStudent(student),
  ),
  IconButton(
  tooltip: 'Delete',
  icon: const Icon(
  Icons.delete_outline,
  color: Colors.redAccent,
  ),
  onPressed: () =>
  _onDeleteStudent(student),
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

class _StudentFormDialog extends StatefulWidget {
  final String title;
  final List parents;
  final List classes;
  final List divisions;
  final String initialName;
  final int? initialParentId;
  final int? initialClassId;
  final int? initialDivisionId;
  final bool initialActive;

  const _StudentFormDialog({
    required this.title,
    required this.parents,
    required this.classes,
    required this.divisions,
    this.initialName = '',
    this.initialParentId,
    this.initialClassId,
    this.initialDivisionId,
    this.initialActive = true,
  });

  @override
  State<_StudentFormDialog> createState() => _StudentFormDialogState();
}

class _StudentFormDialogState extends State<_StudentFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  int? _selectedParentId;
  int? _selectedClassId;
  int? _selectedDivisionId;
  late bool _isActive;

  int _toInt(dynamic raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.tryParse((raw ?? '').toString()) ?? 0;
  }

  List get _divisionsForClass {
    if (_selectedClassId == null) return widget.divisions;
    final matching = widget.divisions
        .where((d) => _toInt(d['class_id']) == _selectedClassId)
        .toList();
    return matching.isNotEmpty ? matching : widget.divisions;
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _isActive = widget.initialActive;

    final parentIds = widget.parents.map((p) => _toInt(p['id'])).toSet();
    if (widget.initialParentId != null &&
        parentIds.contains(widget.initialParentId)) {
      _selectedParentId = widget.initialParentId;
    } else if (widget.parents.isNotEmpty) {
      _selectedParentId = _toInt(widget.parents.first['id']);
    }

    final classIds = widget.classes.map((c) => _toInt(c['id'])).toSet();
    if (widget.initialClassId != null &&
        classIds.contains(widget.initialClassId)) {
      _selectedClassId = widget.initialClassId;
    } else if (widget.classes.isNotEmpty) {
      _selectedClassId = _toInt(widget.classes.first['id']);
    }

    final divIds = _divisionsForClass.map((d) => _toInt(d['id'])).toSet();
    if (widget.initialDivisionId != null &&
        divIds.contains(widget.initialDivisionId)) {
      _selectedDivisionId = widget.initialDivisionId;
    } else if (_divisionsForClass.isNotEmpty) {
      _selectedDivisionId = _toInt(_divisionsForClass.first['id']);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedParentId == null ||
        _selectedClassId == null ||
        _selectedDivisionId == null) {
      return;
    }

    Navigator.of(context).pop({
      'name': _nameController.text.trim(),
      'parent_id': _selectedParentId,
      'class_id': _selectedClassId,
      'division_id': _selectedDivisionId,
      'status': _isActive ? 1 : 0,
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
                  labelText: 'Student Name',
                  hintText: 'e.g. Rony',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter student name'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: widget.parents.any((p) => _toInt(p['id']) == _selectedParentId)
                    ? _selectedParentId
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Parent',
                  border: OutlineInputBorder(),
                ),
                items: widget.parents
                    .map(
                      (p) => DropdownMenuItem<int>(
                    value: _toInt(p['id']),
                    child: Text(
                      '${p['name'] ?? 'Parent'} (${p['mobile'] ?? ''})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                    .toList(),
                onChanged: (val) => setState(() => _selectedParentId = val),
                validator: (v) => v == null ? 'Select a parent' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: widget.classes.any((c) => _toInt(c['id']) == _selectedClassId)
                    ? _selectedClassId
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
                    _selectedClassId = val;
                    final nextDivs = _divisionsForClass;
                    _selectedDivisionId = nextDivs.isNotEmpty
                        ? _toInt(nextDivs.first['id'])
                        : null;
                  });
                },
                validator: (v) => v == null ? 'Select a class' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: divisions.any((d) => _toInt(d['id']) == _selectedDivisionId)
                    ? _selectedDivisionId
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Division',
                  border: OutlineInputBorder(),
                ),
                items: divisions
                    .map(
                      (d) => DropdownMenuItem<int>(
                    value: _toInt(d['id']),
                    child: Text((d['name'] ?? 'Division').toString()),
                  ),
                )
                    .toList(),
                onChanged: (val) => setState(() => _selectedDivisionId = val),
                validator: (v) => v == null ? 'Select a division' : null,
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Active'),
                value: _isActive,
                onChanged: (val) => setState(() => _isActive = val),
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