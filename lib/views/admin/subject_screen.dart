import 'package:flutter/material.dart';

import '../../data/services/AdminServices.dart';

class SubjectsScreen extends StatefulWidget {
  final AdminService? adminService;

  const SubjectsScreen({
    super.key,
    this.adminService,
  });

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  late final AdminService _adminService;

  bool _isLoading = false;
  String? _errorMessage;
  List _subjects = const [];
  String _searchQuery = '';
  int? _statusFilter; // null = All, 1 = Active, 0 = Inactive
  final Set<int> _busySubjectIds = <int>{};

  @override
  void initState() {
  super.initState();
  _adminService = widget.adminService ?? AdminService();

  WidgetsBinding.instance.addPostFrameCallback((_) {
  if (mounted) {
  _fetchSubjects();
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

  bool _isActive(Map<String, dynamic> subject) {
  final dynamic raw = subject['status'] ?? 1;
  if (raw is bool) return raw;
  if (raw is num) return raw != 0;
  final String normalized = raw.toString().trim().toLowerCase();
  return normalized != '0' && normalized != 'inactive' && normalized != 'false';
  }

  List _extractSubjects(dynamic rawData) {
  if (rawData is List) {
  final List rows = [];
  for (final item in rawData) {
  if (item is Map<String, dynamic>) {
  rows.add(item);
  } else if (item is Map) {
  rows.add(Map<String, dynamic>.from(item));
  }
  }
  return rows;
  }

  if (rawData is Map<String, dynamic>) {
  return [rawData];
  }
  if (rawData is Map) {
  return [Map<String, dynamic>.from(rawData)];
  }
  return const [];
  }

  Future<void> _fetchSubjects() async {
  setState(() {
  _isLoading = true;
  _errorMessage = null;
  });

  try {
  final Map<String, dynamic> response = await _adminService.getSubjects();
  if (!mounted) return;

  final List rows =
  _extractSubjects(response['data']);
  final String msg = (response['message'] ?? '').toString().trim();

  setState(() {
  _subjects = rows;
  _isLoading = false;
  if (rows.isEmpty) {
  _errorMessage = msg.isNotEmpty ? msg : 'No subjects found.';
  }
  });
  } catch (e) {
  debugPrint('_fetchSubjects error: $e');
  if (!mounted) return;
  setState(() {
  _subjects = const [];
  _isLoading = false;
  _errorMessage = 'Failed to load subjects.';
  });
  }
  }

  List get _filteredSubjects {
  final String q = _searchQuery.trim().toLowerCase();
  return _subjects.where((s) {
  final bool active = _isActive(s);
  if (_statusFilter == 1 && !active) return false;
  if (_statusFilter == 0 && active) return false;
  if (q.isEmpty) return true;
  final String name = (s['name'] ?? '').toString().toLowerCase();
  return name.contains(q);
  }).toList();
  }

  Future<void> _onAddSubject() async {
  final Map<String, dynamic>? values = await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => const _SubjectFormDialog(title: 'Add Subject'),
  );
  if (values == null || !mounted) return;

  setState(() => _isLoading = true);
  try {
  final Map<String, dynamic> response = await _adminService.addSubject(
  name: values['name'].toString(),
  status: values['status'] as int,
  );
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  await _fetchSubjects();
  if (!mounted) return;
  _showSnack(msg.isNotEmpty ? msg : 'Subject added successfully.');
  } else {
  setState(() => _isLoading = false);
  _showSnack(msg.isNotEmpty ? msg : 'Failed to add subject.');
  }
  } catch (e) {
  debugPrint('_onAddSubject error: $e');
  if (!mounted) return;
  setState(() => _isLoading = false);
  _showSnack('Error adding subject.');
  }
  }

  Future<void> _onEditSubject(Map<String, dynamic> subject) async {
  final int id = _toInt(subject['id']);
  if (id <= 0 || _busySubjectIds.contains(id)) return;

  final Map<String, dynamic>? values = await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => _SubjectFormDialog(
  title: 'Edit Subject',
  initialName: (subject['name'] ?? '').toString(),
  initialActive: _isActive(subject),
  ),
  );
  if (values == null || !mounted) return;

  setState(() => _busySubjectIds.add(id));
  try {
  final Map<String, dynamic> response = await _adminService.updateSubject(
  subjectId: id,
  name: values['name'].toString(),
  status: values['status'] as int,
  );
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  await _fetchSubjects();
  if (!mounted) return;
  _showSnack(msg.isNotEmpty ? msg : 'Subject updated successfully.');
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to update subject.');
  }
  } catch (e) {
  debugPrint('_onEditSubject error: $e');
  if (mounted) _showSnack('Error updating subject.');
  } finally {
  if (mounted) setState(() => _busySubjectIds.remove(id));
  }
  }

  Future<void> _onDeleteSubject(Map<String, dynamic> subject) async {
  final int id = _toInt(subject['id']);
  if (id <= 0 || _busySubjectIds.contains(id)) return;

  final String name = (subject['name'] ?? 'Subject').toString();
  final bool? confirmed = await showDialog<bool>(
  context: context,
  builder: (ctx) => AlertDialog(
  title: const Text('Delete Subject'),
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

  setState(() => _busySubjectIds.add(id));
  try {
  final Map<String, dynamic> response =
  await _adminService.deleteSubject(subjectId: id);
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  setState(() {
  _subjects = _subjects.where((s) => _toInt(s['id']) != id).toList();
  if (_subjects.isEmpty) {
  _errorMessage = 'No subjects found.';
  }
  });
  _showSnack(msg.isNotEmpty ? msg : 'Subject deleted successfully.');
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to delete subject.');
  }
  } catch (e) {
  debugPrint('_onDeleteSubject error: $e');
  if (mounted) _showSnack('Error deleting subject.');
  } finally {
  if (mounted) setState(() => _busySubjectIds.remove(id));
  }
  }

  void _showSnack(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text(message)),
  );
  }

  @override
  Widget build(BuildContext context) {
  final List visibleSubjects = _filteredSubjects;

  return Scaffold(
  appBar: AppBar(
  title: const Text('Subjects'),
  actions: [
  FilledButton.tonalIcon(
  onPressed: _isLoading ? null : _onAddSubject,
  icon: const Icon(Icons.add, size: 18),
  label: const Text('Add'),
  ),
  const SizedBox(width: 4),
  IconButton(
  tooltip: 'Refresh',
  onPressed: _isLoading ? null : _fetchSubjects,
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
  hintText: 'Search subject name',
  prefixIcon: Icon(Icons.search),
  border: OutlineInputBorder(),
  isDense: true,
  ),
  onChanged: (value) => setState(() => _searchQuery = value),
  ),
  const SizedBox(height: 8),
  Row(
  children: [
  ChoiceChip(
  label: const Text('All'),
  selected: _statusFilter == null,
  onSelected: (_) => setState(() => _statusFilter = null),
  ),
  const SizedBox(width: 8),
  ChoiceChip(
  label: const Text('Active'),
  selected: _statusFilter == 1,
  onSelected: (_) => setState(() => _statusFilter = 1),
  ),
  const SizedBox(width: 8),
  ChoiceChip(
  label: const Text('Inactive'),
  selected: _statusFilter == 0,
  onSelected: (_) => setState(() => _statusFilter = 0),
  ),
  ],
  ),
  ],
  ),
  ),
  Expanded(
  child: _isLoading
  ? const Center(child: CircularProgressIndicator())
      : visibleSubjects.isEmpty
  ? Center(
  child: Padding(
  padding: const EdgeInsets.all(24),
  child: Text(
  _errorMessage ?? 'No subjects found.',
  textAlign: TextAlign.center,
  style: const TextStyle(color: Colors.grey),
  ),
  ),
  )
      : ListView.separated(
  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
  itemCount: visibleSubjects.length,
  separatorBuilder: (_, __) => const SizedBox(height: 8),
  itemBuilder: (context, index) {
  final subject = visibleSubjects[index];
  final int id = _toInt(subject['id']);
  final bool isBusy = _busySubjectIds.contains(id);
  final bool active = _isActive(subject);
  final String name =
  (subject['name'] ?? 'Unnamed Subject')
      .toString()
      .trim();

  return Card(
  child: ListTile(
  leading: CircleAvatar(
  backgroundColor:
  Colors.indigo.withValues(alpha: 0.14),
  child: const Icon(
  Icons.menu_book_outlined,
  color: Colors.indigo,
  ),
  ),
  title: Text(
  name,
  style: const TextStyle(
  fontWeight: FontWeight.w600,
  ),
  ),
  subtitle: Text(active ? 'Active' : 'Inactive'),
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
  _onEditSubject(subject),
  ),
  IconButton(
  tooltip: 'Delete',
  icon: const Icon(
  Icons.delete_outline,
  color: Colors.redAccent,
  ),
  onPressed: () =>
  _onDeleteSubject(subject),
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

class _SubjectFormDialog extends StatefulWidget {
  final String title;
  final String initialName;
  final bool initialActive;

  const _SubjectFormDialog({
    required this.title,
    this.initialName = '',
    this.initialActive = true,
  });

  @override
  State<_SubjectFormDialog> createState() => _SubjectFormDialogState();
}

class _SubjectFormDialogState extends State<_SubjectFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _isActive = widget.initialActive;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop({
      'name': _nameController.text.trim(),
      'status': _isActive ? 1 : 0,
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _save(),
              decoration: const InputDecoration(
                labelText: 'Subject Name',
                hintText: 'e.g. science, social science',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Enter subject name' : null,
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