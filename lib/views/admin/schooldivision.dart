import 'dart:core';

import 'package:flutter/material.dart';

import '../../data/admin_model/class_models_entity.dart';
import '../../data/services/AdminServices.dart';

class SchoolClassOption {
  final int id;
  final String name;

  const SchoolClassOption({
    required this.id,
    required this.name,
  });
}

class DivisionsScreen extends StatefulWidget {
  final AdminService? adminService;

  const DivisionsScreen({
    super.key,
    this.adminService,
  });

  @override
  State<DivisionsScreen> createState() => _DivisionsScreenState();
}

class _DivisionsScreenState extends State<DivisionsScreen> {
  late final AdminService _adminService;

  bool _isLoading = false;
  String? _errorMessage;
  List<dynamic> _divisions = const [];
  List<SchoolClassOption> _classOptions = const [];
  int? _filterClassId; // null = All classes
  final Set<String> _busyIds = <String>{};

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

  T? _safeRead<T>(dynamic target, T? Function(dynamic d) reader) {
  if (target == null) return null;
  try {
  return reader(target);
  } on NoSuchMethodError {
  return null;
  }
  }

  bool _isSuccessFlag(dynamic raw) {
  return raw == true ||
  raw == 1 ||
  raw?.toString().toLowerCase() == 'true';
  }

  Future<void> _loadInitialData() async {
  setState(() {
  _isLoading = true;
  _errorMessage = null;
  });

  await Future.wait([
  _fetchClassOptions(),
  _fetchDivisions(showLoader: false),
  ]);

  if (mounted) {
  setState(() => _isLoading = false);
  }
  }

  Future<void> _fetchClassOptions() async {
  try {
  final ClassModelsEntity entity = await _adminService.getSchoolClasses();
  final List<dynamic> rows =
  (_safeRead(entity, (d) => d.data) as List<dynamic>?) ?? const [];

  final List<SchoolClassOption> parsed = [];
  for (final row in rows) {
  final dynamic rawId =
  row is Map ? row['id'] : _safeRead(row, (d) => d.id);
  final dynamic rawName =
  row is Map ? row['name'] : _safeRead(row, (d) => d.name);
  final int? id = int.tryParse((rawId ?? '').toString());
  if (id != null) {
  parsed.add(
  SchoolClassOption(
  id: id,
  name: (rawName ?? 'Class $id').toString().trim(),
  ),
  );
  }
  }

  if (!mounted) return;
  setState(() => _classOptions = parsed);
  } catch (e) {
  debugPrint('_fetchClassOptions error: $e');
  }
  }

  Future<void> _fetchDivisions({bool showLoader = true}) async {
  if (showLoader) {
  setState(() {
  _isLoading = true;
  _errorMessage = null;
  });
  }

  try {
  final Map<String, dynamic> response = await _adminService.getDivisions();
  if (!mounted) return;

  final bool success = _isSuccessFlag(response['success']);
  final String message = (response['message'] ?? '').toString().trim();
  final dynamic rawData = response['data'];

  final List parsed = [];
  if (rawData is List) {
  for (final item in rawData) {
  if (item is Map<String, dynamic>) {
  parsed.add(item);
  } else if (item is Map) {
  parsed.add(Map<String, dynamic>.from(item));
  }
  }
  }

  setState(() {
  _divisions = parsed;
  if (showLoader) _isLoading = false;
  if (parsed.isEmpty) {
  _errorMessage =
  (!success && message.isNotEmpty) ? message : 'No divisions found.';
  } else {
  _errorMessage = null;
  }
  });
  } catch (e) {
  debugPrint('_fetchDivisions error: $e');
  if (!mounted) return;
  setState(() {
  _divisions = const [];
  if (showLoader) _isLoading = false;
  _errorMessage = 'Failed to load divisions.';
  });
  }
  }

  String _divisionId(Map<String, dynamic> item, int index) {
  final String id = (item['id'] ?? '').toString().trim();
  return id.isNotEmpty ? id : 'index_$index';
  }

  int _divisionClassId(Map<String, dynamic> item) {
  final dynamic raw = item['class_id'];
  if (raw is int) return raw;
  final int? parsed = int.tryParse((raw ?? '').toString());
  if (parsed != null) return parsed;

  final dynamic schoolClass = item['school_class'];
  if (schoolClass is Map) {
  return int.tryParse((schoolClass['id'] ?? '').toString()) ?? 0;
  }
  return 0;
  }

  String _divisionClassName(Map<String, dynamic> item) {
  final dynamic schoolClass = item['school_class'];
  if (schoolClass is Map && schoolClass['name'] != null) {
  return schoolClass['name'].toString().trim();
  }
  final int classId = _divisionClassId(item);
  for (final opt in _classOptions) {
  if (opt.id == classId) return opt.name;
  }
  return classId > 0 ? 'Class #$classId' : 'Unassigned';
  }

  bool _isActive(Map<String, dynamic> item) {
  final dynamic status = item['status'] ?? 1;
  if (status is bool) return status;
  if (status is num) return status != 0;
  final String normalized = status.toString().trim().toLowerCase();
  return normalized != '0' && normalized != 'inactive' && normalized != 'false';
  }

  List get _filteredDivisions {
  if (_filterClassId == null) return _divisions;
  return _divisions
      .where((item) => _divisionClassId(item) == _filterClassId)
      .toList();
  }

  Future<void> _onAddDivision() async {
  final Map<String, dynamic>? result =
  await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => _DivisionFormDialog(
  dialogTitle: 'Add Division',
  classOptions: _classOptions,
  initialClassId:
  _filterClassId ?? (_classOptions.isNotEmpty ? _classOptions.first.id : 1),
  ),
  );

  if (result == null || !mounted) return;

  setState(() => _isLoading = true);
  try {
  final Map<String, dynamic> response = await _adminService.addDivision(
  name: result['name'].toString(),
  classId: result['class_id'] as int,
  status: result['status'] as int,
  );

  if (!mounted) return;

  final bool success = _isSuccessFlag(response['success']);
  final String message = (response['message'] ?? '').toString().trim();

  if (success) {
  await _fetchDivisions(showLoader: false);
  if (!mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
  content: Text(
  message.isNotEmpty ? message : 'Division added successfully.',
  ),
  ),
  );
  } else {
  ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
  content: Text(
  message.isNotEmpty ? message : 'Failed to add division.',
  ),
  ),
  );
  }
  } finally {
  if (mounted) {
  setState(() => _isLoading = false);
  }
  }
  }

  Future<void> _onEditDivision(Map<String, dynamic> item, int index) async {
  final String id = _divisionId(item, index);
  if (_busyIds.contains(id)) return;

  final Map<String, dynamic>? result =
  await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => _DivisionFormDialog(
  dialogTitle: 'Edit Division',
  classOptions: _classOptions,
  initialName: (item['name'] ?? '').toString(),
  initialClassId: _divisionClassId(item),
  initialActive: _isActive(item),
  ),
  );

  if (result == null || !mounted) return;

  setState(() => _busyIds.add(id));
  try {
  final Map<String, dynamic> response = await _adminService.updateDivision(
  divisionId: id,
  name: result['name'].toString(),
  classId: result['class_id'] as int,
  status: result['status'] as int,
  );

  if (!mounted) return;

  final bool success = _isSuccessFlag(response['success']);
  final String message = (response['message'] ?? '').toString().trim();

  if (success) {
  await _fetchDivisions(showLoader: false);
  if (!mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
  content: Text(
  message.isNotEmpty ? message : 'Division updated successfully.',
  ),
  ),
  );
  } else {
  ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
  content: Text(
  message.isNotEmpty ? message : 'Failed to update division.',
  ),
  ),
  );
  }
  } finally {
  if (mounted) {
  setState(() => _busyIds.remove(id));
  }
  }
  }

  Future<void> _onDeleteDivision(Map<String, dynamic> item, int index) async {
  final String id = _divisionId(item, index);
  if (_busyIds.contains(id)) return;

  final String name = (item['name'] ?? 'Division').toString();
  final bool? confirmed = await showDialog<bool>(
  context: context,
  builder: (BuildContext dialogContext) {
  return AlertDialog(
  title: const Text('Delete Division'),
  content: Text('Delete "$name"?'),
  actions: [
  TextButton(
  onPressed: () => Navigator.of(dialogContext).pop(false),
  child: const Text('Cancel'),
  ),
  FilledButton(
  style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
  onPressed: () => Navigator.of(dialogContext).pop(true),
  child: const Text('Delete'),
  ),
  ],
  );
  },
  );

  if (confirmed != true || !mounted) return;

  setState(() => _busyIds.add(id));
  try {
  final Map<String, dynamic> response =
  await _adminService.deleteDivision(divisionId: id);

  if (!mounted) return;

  final bool success = _isSuccessFlag(response['success']);
  final String message = (response['message'] ?? '').toString().trim();

  if (success) {
  setState(() {
  _divisions = _divisions
      .where((row) => (row['id'] ?? '').toString() != id)
      .toList();
  if (_divisions.isEmpty) {
  _errorMessage = 'No divisions found.';
  }
  });
  ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
  content: Text(
  message.isNotEmpty ? message : 'Division deleted successfully.',
  ),
  ),
  );
  } else {
  ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
  content: Text(
  message.isNotEmpty ? message : 'Failed to delete division.',
  ),
  ),
  );
  }
  } finally {
  if (mounted) {
  setState(() => _busyIds.remove(id));
  }
  }
  }

  @override
  Widget build(BuildContext context) {
  final List visibleList = _filteredDivisions;

  return Scaffold(
  appBar: AppBar(
  title: const Text('Divisions'),
  actions: [
  FilledButton.tonalIcon(
  onPressed: _isLoading ? null : _onAddDivision,
  icon: const Icon(Icons.add, size: 18),
  label: const Text('Add'),
  ),
  const SizedBox(width: 4),
  IconButton(
  tooltip: 'Refresh',
  onPressed: _isLoading ? null : _loadInitialData,
  icon: const Icon(Icons.refresh),
  ),
  ],
  ),
  body: Column(
  children: [
  if (_classOptions.isNotEmpty)
  Padding(
  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
  child: DropdownButtonFormField<int?>(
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
  ..._classOptions.map(
  (opt) => DropdownMenuItem<int?>(
  value: opt.id,
  child: Text(opt.name),
  ),
  ),
  ],
  onChanged: _isLoading
  ? null
      : (int? value) => setState(() => _filterClassId = value),
  ),
  ),
  Expanded(
  child: _isLoading
  ? const Center(child: CircularProgressIndicator())
      : visibleList.isEmpty
  ? Center(
  child: Padding(
  padding: const EdgeInsets.all(24),
  child: Text(
  _errorMessage ?? 'No divisions found.',
  textAlign: TextAlign.center,
  style: const TextStyle(color: Colors.grey),
  ),
  ),
  )
      : ListView.separated(
  padding: const EdgeInsets.all(16),
  itemCount: visibleList.length,
  separatorBuilder: (_, __) => const SizedBox(height: 8),
  itemBuilder: (BuildContext context, int index) {
  final Map<String, dynamic> item = visibleList[index];
  final String id = _divisionId(item, index);
  final bool isBusy = _busyIds.contains(id);
  final bool active = _isActive(item);
  final String className = _divisionClassName(item);

  return Card(
  child: ListTile(
  leading: CircleAvatar(
  backgroundColor:
  Colors.brown.withValues(alpha: 0.14),
  child: const Icon(
  Icons.account_tree_outlined,
  color: Colors.brown,
  ),
  ),
  title: Text(
  (item['name'] ?? 'Unnamed Division').toString(),
  style: const TextStyle(
  fontWeight: FontWeight.w600,
  ),
  ),
  subtitle: Text(
  '$className • ${active ? 'Active' : 'Inactive'}',
  ),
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
  _onEditDivision(item, index),
  ),
  IconButton(
  tooltip: 'Delete',
  icon: const Icon(
  Icons.delete_outline,
  color: Colors.redAccent,
  ),
  onPressed: () =>
  _onDeleteDivision(item, index),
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

class _DivisionFormDialog extends StatefulWidget {
  final String dialogTitle;
  final List<SchoolClassOption> classOptions;
  final String initialName;
  final int initialClassId;
  final bool initialActive;

  const _DivisionFormDialog({
    required this.dialogTitle,
    required this.classOptions,
    this.initialName = '',
    this.initialClassId = 1,
    this.initialActive = true,
  });

  @override
  State<_DivisionFormDialog> createState() => _DivisionFormDialogState();
}

class _DivisionFormDialogState extends State<_DivisionFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _classIdController;
  int? _selectedClassId;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _classIdController =
        TextEditingController(text: widget.initialClassId.toString());
    _isActive = widget.initialActive;

    final bool existsInOptions =
    widget.classOptions.any((c) => c.id == widget.initialClassId);
    if (existsInOptions) {
      _selectedClassId = widget.initialClassId;
    } else if (widget.classOptions.isNotEmpty) {
      _selectedClassId = widget.classOptions.first.id;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _classIdController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final int? classId = widget.classOptions.isNotEmpty
        ? _selectedClassId
        : int.tryParse(_classIdController.text.trim());

    if (classId == null || classId <= 0) return;

    Navigator.of(context).pop({
      'name': _nameController.text.trim(),
      'class_id': classId,
      'status': _isActive ? 1 : 0,
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.dialogTitle),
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
                  labelText: 'Division Name',
                  hintText: 'e.g. A, B, division B',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter division name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              if (widget.classOptions.isNotEmpty)
                DropdownButtonFormField<int>(
                  value: _selectedClassId,
                  decoration: const InputDecoration(
                    labelText: 'School Class',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.classOptions
                      .map(
                        (opt) => DropdownMenuItem<int>(
                      value: opt.id,
                      child: Text(opt.name),
                    ),
                  )
                      .toList(),
                  onChanged: (int? val) => setState(() => _selectedClassId = val),
                  validator: (value) => value == null ? 'Select a class' : null,
                )
              else
                TextFormField(
                  controller: _classIdController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Class ID',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final int? parsed = int.tryParse((value ?? '').trim());
                    if (parsed == null || parsed <= 0) {
                      return 'Enter valid class ID';
                    }
                    return null;
                  },
                ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Active'),
                value: _isActive,
                onChanged: (bool val) => setState(() => _isActive = val),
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