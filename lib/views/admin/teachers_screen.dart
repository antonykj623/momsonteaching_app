import 'package:flutter/material.dart';

import '../../data/admin_model/class_models_entity.dart';
import '../../data/services/AdminServices.dart';

class TeachersScreen extends StatefulWidget {
  final AdminService? adminService;

  const TeachersScreen({
    super.key,
    this.adminService,
  });

  @override
  State<TeachersScreen> createState() => _TeachersScreenState();
}

class _TeachersScreenState extends State<TeachersScreen> {
  static const int _teacherUserType = 3;

  late final AdminService _adminService;

  bool _isLoading = false;
  String? _errorMessage;

  List _teachers = const [];
  List _assignments = const [];
  List _classes = const [];
  List _divisions = const [];

  String _searchQuery = '';
  final Set<int> _busyTeacherIds = <int>{};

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

  Future<void> _loadAllData() async {
  setState(() {
  _isLoading = true;
  _errorMessage = null;
  });

  try {
  final results = await Future.wait([
  _adminService.getUsersByType(userType: _teacherUserType),
  _adminService.getTeacherClassAssignments(),
  _adminService.getSchoolClasses(),
  _adminService.getDivisions(),
  ]);

  if (!mounted) return;

  final Map<String, dynamic> teachersRes =
  results[0] as Map<String, dynamic>;
  final Map<String, dynamic> assignmentsRes =
  results[1] as Map<String, dynamic>;
  final ClassModelsEntity classesEntity = results[2] as ClassModelsEntity;
  final Map<String, dynamic> divisionsRes =
  results[3] as Map<String, dynamic>;

  final List teachers = _toMapList(teachersRes['data']);
  final List assignments =
  _toMapList(assignmentsRes['data']);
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
  _teachers = teachers;
  _assignments = assignments;
  _classes = classes;
  _divisions = divisions;
  _isLoading = false;
  if (teachers.isEmpty) {
  final String msg = (teachersRes['message'] ?? '').toString().trim();
  _errorMessage = msg.isNotEmpty ? msg : 'No teachers found.';
  }
  });
  } catch (e) {
  debugPrint('_loadAllData error: $e');
  if (!mounted) return;
  setState(() {
  _isLoading = false;
  _errorMessage = 'Failed to load teachers.';
  });
  }
  }

  List _assignmentsForTeacher(int teacherId) {
  return _assignments
      .where((a) => _toInt(a['teacher_id']) == teacherId)
      .toList();
  }

  String _assignmentSummary(Map<String, dynamic> assignment) {
  final Map<String, dynamic> schoolClass = assignment['school_class'] is Map
  ? Map<String, dynamic>.from(assignment['school_class'] as Map)
      : const {};
  final Map<String, dynamic> division = assignment['division'] is Map
  ? Map<String, dynamic>.from(assignment['division'] as Map)
      : const {};

  final int classId = _toInt(assignment['class_id']);
  final int divisionId = _toInt(assignment['division_id']);

  String className = (schoolClass['name'] ?? '').toString().trim();
  if (className.isEmpty) {
  final match = _classes.where((c) => _toInt(c['id']) == classId);
  className = match.isNotEmpty
  ? (match.first['name'] ?? 'Class $classId').toString()
      : 'Class $classId';
  }

  String divisionName = (division['name'] ?? '').toString().trim();
  if (divisionName.isEmpty) {
  final match = _divisions.where((d) => _toInt(d['id']) == divisionId);
  divisionName = match.isNotEmpty
  ? (match.first['name'] ?? 'Div $divisionId').toString()
      : 'Div $divisionId';
  }

  final bool active = _toInt(assignment['status'], fallback: 1) != 0;
  return '$className - $divisionName${active ? '' : ' (Inactive)'}';
  }

  List get _filteredTeachers {
  final String q = _searchQuery.trim().toLowerCase();
  if (q.isEmpty) return _teachers;
  return _teachers.where((t) {
  final String name = (t['name'] ?? '').toString().toLowerCase();
  final String email = (t['email'] ?? '').toString().toLowerCase();
  final String mobile = (t['mobile'] ?? '').toString().toLowerCase();
  return name.contains(q) || email.contains(q) || mobile.contains(q);
  }).toList();
  }

  Future<void> _onAddTeacher() async {
  final Map<String, dynamic>? values = await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => const _TeacherFormDialog(title: 'Add Teacher'),
  );
  if (values == null || !mounted) return;

  setState(() => _isLoading = true);
  try {
  final Map<String, dynamic> response = await _adminService.addUser(
  name: values['name'].toString(),
  email: values['email'].toString(),
  mobile: values['mobile'].toString(),
  userType: _teacherUserType,
  password: values['password']?.toString(),
  );
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  await _loadAllData();
  if (!mounted) return;
  _showSnack(msg.isNotEmpty ? msg : 'Teacher added successfully.');
  } else {
  setState(() => _isLoading = false);
  _showSnack(msg.isNotEmpty ? msg : 'Failed to add teacher.');
  }
  } catch (e) {
  debugPrint('_onAddTeacher error: $e');
  if (!mounted) return;
  setState(() => _isLoading = false);
  _showSnack('Error adding teacher.');
  }
  }

  Future<void> _onEditTeacher(Map<String, dynamic> teacher) async {
  final int id = _toInt(teacher['id']);
  if (id <= 0 || _busyTeacherIds.contains(id)) return;

  final Map<String, dynamic>? values = await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => _TeacherFormDialog(
  title: 'Edit Teacher',
  initialName: (teacher['name'] ?? '').toString(),
  initialEmail: (teacher['email'] ?? '').toString(),
  initialMobile: (teacher['mobile'] ?? '').toString(),
  isEditing: true,
  ),
  );
  if (values == null || !mounted) return;

  setState(() => _busyTeacherIds.add(id));
  try {
  final Map<String, dynamic> response = await _adminService.updateUser(
  id: id,
  name: values['name'].toString(),
  email: values['email'].toString(),
  mobile: values['mobile'].toString(),
  userType: _teacherUserType,
  password: values['password']?.toString(),
  );
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  await _loadAllData();
  if (!mounted) return;
  _showSnack(msg.isNotEmpty ? msg : 'Teacher updated successfully.');
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to update teacher.');
  }
  } catch (e) {
  debugPrint('_onEditTeacher error: $e');
  if (mounted) _showSnack('Error updating teacher.');
  } finally {
  if (mounted) setState(() => _busyTeacherIds.remove(id));
  }
  }

  Future<void> _onDeleteTeacher(Map<String, dynamic> teacher) async {
  final int id = _toInt(teacher['id']);
  if (id <= 0 || _busyTeacherIds.contains(id)) return;

  final String name = (teacher['name'] ?? 'Teacher').toString();
  final bool? confirmed = await showDialog<bool>(
  context: context,
  builder: (ctx) => AlertDialog(
  title: const Text('Delete Teacher'),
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

  setState(() => _busyTeacherIds.add(id));
  try {
  final Map<String, dynamic> response =
  await _adminService.deleteUser(userId: id);
  if (!mounted) return;

  if (_isSuccess(response['success'])) {
  setState(() {
  _teachers =
  _teachers.where((t) => _toInt(t['id']) != id).toList();
  _assignments = _assignments
      .where((a) => _toInt(a['teacher_id']) != id)
      .toList();
  });
  _showSnack('Teacher deleted successfully.');
  } else {
  final String msg = (response['message'] ?? '').toString().trim();
  _showSnack(msg.isNotEmpty ? msg : 'Failed to delete teacher.');
  }
  } catch (e) {
  debugPrint('_onDeleteTeacher error: $e');
  if (mounted) _showSnack('Error deleting teacher.');
  } finally {
  if (mounted) setState(() => _busyTeacherIds.remove(id));
  }
  }

  Future<void> _openAssignmentsSheet(Map<String, dynamic> teacher) async {
  final int teacherId = _toInt(teacher['id']);
  if (teacherId <= 0) return;
  final String teacherName = (teacher['name'] ?? 'Teacher').toString();

  await showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (sheetContext) {
  return StatefulBuilder(
  builder: (context, setSheetState) {
  final List teacherAssignments =
  _assignmentsForTeacher(teacherId);

  Future<void> addOrEdit({Map<String, dynamic>? existing}) async {
  final Map<String, dynamic>? result =
  await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => _TeacherAssignmentDialog(
  title: existing == null
  ? 'Assign Class & Division'
      : 'Update Assignment',
  classes: _classes,
  divisions: _divisions,
  initialClassId:
  existing != null ? _toInt(existing['class_id']) : null,
  initialDivisionId: existing != null
  ? _toInt(existing['division_id'])
      : null,
  initialActive: existing == null
  ? true
      : _toInt(existing['status'], fallback: 1) != 0,
  ),
  );
  if (result == null || !mounted) return;

  final Map<String, dynamic> res = existing == null
  ? await _adminService.addTeacherClassAssignment(
  teacherId: teacherId,
  classId: result['class_id'] as int,
  divisionId: result['division_id'] as int,
  status: result['status'] as int,
  )
      : await _adminService.updateTeacherClassAssignment(
  assignmentId: _toInt(existing['id']),
  teacherId: teacherId,
  classId: result['class_id'] as int,
  divisionId: result['division_id'] as int,
  status: result['status'] as int,
  );
  if (!mounted) return;

  final bool ok = _isSuccess(res['success']);
  final String msg = (res['message'] ?? '').toString().trim();
  if (ok) {
  final fresh = await _adminService.getTeacherClassAssignments();
  if (!mounted) return;
  setState(() => _assignments = _toMapList(fresh['data']));
  setSheetState(() {});
  _showSnack(
  msg.isNotEmpty ? msg : 'Assignment saved successfully.',
  );
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to save assignment.');
  }
  }

  Future<void> removeAssignment(Map<String, dynamic> row) async {
  final int assignmentId = _toInt(row['id']);
  if (assignmentId <= 0) return;

  final Map<String, dynamic> res = await _adminService
      .deleteTeacherClassAssignment(assignmentId: assignmentId);
  if (!mounted) return;

  if (_isSuccess(res['success'])) {
  setState(() {
  _assignments = _assignments
      .where((a) => _toInt(a['id']) != assignmentId)
      .toList();
  });
  setSheetState(() {});
  _showSnack('Assignment removed.');
  } else {
  final String msg = (res['message'] ?? '').toString().trim();
  _showSnack(
  msg.isNotEmpty ? msg : 'Failed to remove assignment.',
  );
  }
  }

  return SafeArea(
  child: Padding(
  padding: EdgeInsets.fromLTRB(
  16,
  16,
  16,
  16 + MediaQuery.of(context).viewInsets.bottom,
  ),
  child: Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
  Row(
  children: [
  Expanded(
  child: Text(
  '$teacherName — Assignments',
  style: Theme.of(context).textTheme.titleMedium,
  ),
  ),
  FilledButton.tonalIcon(
  onPressed: () => addOrEdit(),
  icon: const Icon(Icons.add, size: 18),
  label: const Text('Assign'),
  ),
  ],
  ),
  const SizedBox(height: 12),
  if (teacherAssignments.isEmpty)
  const Padding(
  padding: EdgeInsets.symmetric(vertical: 24),
  child: Text(
  'No class or division assigned yet.',
  textAlign: TextAlign.center,
  style: TextStyle(color: Colors.grey),
  ),
  )
  else
  ConstrainedBox(
  constraints: const BoxConstraints(maxHeight: 320),
  child: ListView.separated(
  shrinkWrap: true,
  itemCount: teacherAssignments.length,
  separatorBuilder: (_, __) => const Divider(height: 1),
  itemBuilder: (_, idx) {
  final row = teacherAssignments[idx];
  return ListTile(
  contentPadding: EdgeInsets.zero,
  leading: const Icon(Icons.class_outlined),
  title: Text(_assignmentSummary(row)),
  trailing: Row(
  mainAxisSize: MainAxisSize.min,
  children: [
  IconButton(
  tooltip: 'Edit Assignment',
  icon: const Icon(
  Icons.edit_outlined,
  color: Colors.blue,
  ),
  onPressed: () => addOrEdit(existing: row),
  ),
  IconButton(
  tooltip: 'Remove Assignment',
  icon: const Icon(
  Icons.delete_outline,
  color: Colors.redAccent,
  ),
  onPressed: () => removeAssignment(row),
  ),
  ],
  ),
  );
  },
  ),
  ),
  ],
  ),
  ),
  );
  },
  );
  },
  );
  }

  void _showSnack(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text(message)),
  );
  }

  @override
  Widget build(BuildContext context) {
  final List visibleTeachers = _filteredTeachers;

  return Scaffold(
  appBar: AppBar(
  title: const Text('Teachers'),
  actions: [
  FilledButton.tonalIcon(
  onPressed: _isLoading ? null : _onAddTeacher,
  icon: const Icon(Icons.person_add_alt_1, size: 18),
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
  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
  child: TextField(
  decoration: const InputDecoration(
  hintText: 'Search teacher by name, email, or mobile',
  prefixIcon: Icon(Icons.search),
  border: OutlineInputBorder(),
  isDense: true,
  ),
  onChanged: (value) => setState(() => _searchQuery = value),
  ),
  ),
  Expanded(
  child: _isLoading
  ? const Center(child: CircularProgressIndicator())
      : visibleTeachers.isEmpty
  ? Center(
  child: Padding(
  padding: const EdgeInsets.all(24),
  child: Text(
  _errorMessage ?? 'No teachers found.',
  textAlign: TextAlign.center,
  style: const TextStyle(color: Colors.grey),
  ),
  ),
  )
      : ListView.separated(
  padding: const EdgeInsets.all(16),
  itemCount: visibleTeachers.length,
  separatorBuilder: (_, __) => const SizedBox(height: 8),
  itemBuilder: (context, index) {
  final teacher = visibleTeachers[index];
  final int id = _toInt(teacher['id']);
  final bool isBusy = _busyTeacherIds.contains(id);
  final List assigned =
  _assignmentsForTeacher(id);

  return Card(
  child: Padding(
  padding: const EdgeInsets.symmetric(vertical: 6),
  child: ListTile(
  leading: CircleAvatar(
  backgroundColor:
  Colors.indigo.withValues(alpha: 0.14),
  child: Text(
  (teacher['name'] ?? 'T')
      .toString()
      .trim()
      .characters
      .firstOrNull
      ?.toUpperCase() ??
  'T',
  style: const TextStyle(
  color: Colors.indigo,
  fontWeight: FontWeight.bold,
  ),
  ),
  ),
  title: Text(
  (teacher['name'] ?? 'Unnamed Teacher')
      .toString(),
  style: const TextStyle(
  fontWeight: FontWeight.w600,
  ),
  ),
  subtitle: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
  Text(
  '${teacher['email'] ?? ''} • ${teacher['mobile'] ?? ''}',
  ),
  const SizedBox(height: 6),
  if (assigned.isEmpty)
  const Text(
  'No class/division assigned',
  style: TextStyle(
  fontSize: 12,
  color: Colors.grey,
  ),
  )
  else
  Wrap(
  spacing: 6,
  runSpacing: 4,
  children: assigned
      .map(
  (a) => Chip(
  visualDensity:
  VisualDensity.compact,
  label: Text(
  _assignmentSummary(a),
  style: const TextStyle(
  fontSize: 11,
  ),
  ),
  ),
  )
      .toList(),
  ),
  ],
  ),
  trailing: isBusy
  ? const SizedBox(
  width: 20,
  height: 20,
  child: CircularProgressIndicator(
  strokeWidth: 2,
  ),
  )
      : PopupMenuButton<String>(
  onSelected: (action) {
  if (action == 'assign') {
  _openAssignmentsSheet(teacher);
  } else if (action == 'edit') {
  _onEditTeacher(teacher);
  } else if (action == 'delete') {
  _onDeleteTeacher(teacher);
  }
  },
  itemBuilder: (_) => const [
  PopupMenuItem(
  value: 'assign',
  child: Text('Assign Class/Division'),
  ),
  PopupMenuItem(
  value: 'edit',
  child: Text('Edit Teacher'),
  ),
  PopupMenuItem(
  value: 'delete',
  child: Text('Delete Teacher'),
  ),
  ],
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

class _TeacherFormDialog extends StatefulWidget {
  final String title;
  final String initialName;
  final String initialEmail;
  final String initialMobile;
  final bool isEditing;

  const _TeacherFormDialog({
    required this.title,
    this.initialName = '',
    this.initialEmail = '',
    this.initialMobile = '',
    this.isEditing = false,
  });

  @override
  State<_TeacherFormDialog> createState() => _TeacherFormDialogState();
}

class _TeacherFormDialogState extends State<_TeacherFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _mobileController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _emailController = TextEditingController(text: widget.initialEmail);
    _mobileController = TextEditingController(text: widget.initialMobile);
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop({
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'mobile': _mobileController.text.trim(),
      'password': _passwordController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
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
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Enter name' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final text = (v ?? '').trim();
                  if (text.isEmpty || !text.contains('@')) {
                    return 'Enter valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _mobileController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().length < 7)
                    ? 'Enter valid mobile'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: widget.isEditing
                      ? 'New Password (optional)'
                      : 'Password',
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  if (!widget.isEditing && (v ?? '').trim().isEmpty) {
                    return 'Enter password';
                  }
                  return null;
                },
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

class _TeacherAssignmentDialog extends StatefulWidget {
  final String title;
  final List classes;
  final List divisions;
  final int? initialClassId;
  final int? initialDivisionId;
  final bool initialActive;

  const _TeacherAssignmentDialog({
    required this.title,
    required this.classes,
    required this.divisions,
    this.initialClassId,
    this.initialDivisionId,
    this.initialActive = true,
  });

  @override
  State<_TeacherAssignmentDialog> createState() =>
      _TeacherAssignmentDialogState();
}

class _TeacherAssignmentDialogState extends State<_TeacherAssignmentDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  int? _classId;
  int? _divisionId;
  late bool _isActive;

  int _toInt(dynamic raw) {
    if (raw is int) return raw;
    return int.tryParse((raw ?? '').toString()) ?? 0;
  }

  List get _filteredDivisions {
    if (_classId == null) return widget.divisions;
    final matching = widget.divisions
        .where((d) => _toInt(d['class_id']) == _classId)
        .toList();
    return matching.isNotEmpty ? matching : widget.divisions;
  }

  @override
  void initState() {
    super.initState();
    _isActive = widget.initialActive;

    final classIds = widget.classes.map((c) => _toInt(c['id'])).toSet();
    if (widget.initialClassId != null && classIds.contains(widget.initialClassId)) {
      _classId = widget.initialClassId;
    } else if (widget.classes.isNotEmpty) {
      _classId = _toInt(widget.classes.first['id']);
    }

    final divIds = _filteredDivisions.map((d) => _toInt(d['id'])).toSet();
    if (widget.initialDivisionId != null &&
        divIds.contains(widget.initialDivisionId)) {
      _divisionId = widget.initialDivisionId;
    } else if (_filteredDivisions.isNotEmpty) {
      _divisionId = _toInt(_filteredDivisions.first['id']);
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_classId == null || _divisionId == null) return;

    Navigator.of(context).pop({
      'class_id': _classId,
      'division_id': _divisionId,
      'status': _isActive ? 1 : 0,
    });
  }

  @override
  Widget build(BuildContext context) {
    final divisions = _filteredDivisions;

    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              value: _classId,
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
                  final nextDivs = _filteredDivisions;
                  _divisionId =
                  nextDivs.isNotEmpty ? _toInt(nextDivs.first['id']) : null;
                });
              },
              validator: (v) => v == null ? 'Select a class' : null,
            ),
            const SizedBox(height: 12),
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
                  child: Text((d['name'] ?? 'Division').toString()),
                ),
              )
                  .toList(),
              onChanged: (val) => setState(() => _divisionId = val),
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