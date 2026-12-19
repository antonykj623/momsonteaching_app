import 'package:flutter/material.dart';

import '../../data/admin_model/class_models_entity.dart';
import '../../data/services/AdminServices.dart';

class FeeCollectionScreen extends StatefulWidget {
  final AdminService? adminService;

  const FeeCollectionScreen({
    super.key,
    this.adminService,
  });

  @override
  State<FeeCollectionScreen> createState() => _FeeCollectionScreenState();
}

class _FeeCollectionScreenState extends State<FeeCollectionScreen> {
  late final AdminService _adminService;

  bool _isLoading = false;
  String? _errorMessage;

  List _fees = const [];
  List _classes = const [];
  List _divisions = const [];
  List _parents = const [];
  List _students = const [];

  int? _filterClassId;
  int? _filterDivisionId;
  int? _filterParentId;
  int? _filterStudentId;
  int? _filterPaidStatus; // null | 1 | 0
  int? _filterVerifiedStatus; // null | 1 | 0
  String _searchQuery = '';
  final Set<int> _busyFeeIds = <int>{};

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

  double _toDouble(dynamic raw, {double fallback = 0}) {
  if (raw is double) return raw;
  if (raw is num) return raw.toDouble();
  return double.tryParse((raw ?? '').toString()) ?? fallback;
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
  _adminService.getUsersByType(userType: 4),
  _adminService.getStudents(),
  ]);

  if (!mounted) return;

  final ClassModelsEntity classesEntity = results[0] as ClassModelsEntity;
  final Map<String, dynamic> divisionsRes =
  results[1] as Map<String, dynamic>;
  final Map<String, dynamic> parentsRes =
  results[2] as Map<String, dynamic>;
  final Map<String, dynamic> studentsRes =
  results[3] as Map<String, dynamic>;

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
  _parents = _toMapList(parentsRes['data']);
  _students = _toMapList(studentsRes['data']);
  });

  await _fetchFees(showLoader: true);
  } catch (e) {
  debugPrint('_loadInitialData error: $e');
  if (!mounted) return;
  await _fetchFees(showLoader: true);
  }
  }

  Future<void> _fetchFees({bool showLoader = true}) async {
  if (showLoader) {
  setState(() {
  _isLoading = true;
  _errorMessage = null;
  });
  }

  try {
  final Map<String, dynamic> response =
  await _adminService.getFeeCollections(
  parentId: _filterParentId,
  studentId: _filterStudentId,
  paidStatus: _filterPaidStatus,
  verifiedStatus: _filterVerifiedStatus,
  );
  if (!mounted) return;

  final List rows = _toMapList(response['data']);
  final String msg = (response['message'] ?? '').toString().trim();

  setState(() {
  _fees = rows;
  if (showLoader) _isLoading = false;
  if (rows.isEmpty) {
  _errorMessage = msg.isNotEmpty ? msg : 'No fee records found.';
  } else {
  _errorMessage = null;
  }
  });
  } catch (e) {
  debugPrint('_fetchFees error: $e');
  if (!mounted) return;
  setState(() {
  _fees = const [];
  if (showLoader) _isLoading = false;
  _errorMessage = 'Failed to load fee records.';
  });
  }
  }

  Map<String, dynamic> _resolveStudent(Map<String, dynamic> fee) {
  final nested = _nestedMap(fee, 'student');
  if (nested.isNotEmpty) return nested;
  final int studentId = _toInt(fee['student_id']);
  final match = _students.where((s) => _toInt(s['id']) == studentId);
  return match.isNotEmpty ? match.first : const {};
  }

  int _feeClassId(Map<String, dynamic> fee) {
  final student = _resolveStudent(fee);
  return _toInt(student['class']);
  }

  int _feeDivisionId(Map<String, dynamic> fee) {
  final student = _resolveStudent(fee);
  return _toInt(student['division']);
  }

  String _studentName(Map<String, dynamic> fee) {
  final student = _resolveStudent(fee);
  final String name = (student['name'] ?? '').toString().trim();
  if (name.isNotEmpty) return name;
  return 'Student #${_toInt(fee['student_id'])}';
  }

  String _parentName(Map<String, dynamic> fee) {
  final parent = _nestedMap(fee, 'parent_user');
  final String name = (parent['name'] ?? '').toString().trim();
  if (name.isNotEmpty) return name;
  final int parentId = _toInt(fee['parent_id']);
  final match = _parents.where((p) => _toInt(p['id']) == parentId);
  return match.isNotEmpty
  ? (match.first['name'] ?? 'Parent #$parentId').toString()
      : 'Parent #$parentId';
  }

  String _classDivisionLabel(Map<String, dynamic> fee) {
  final int classId = _feeClassId(fee);
  final int divId = _feeDivisionId(fee);
  final classMatch = _classes.where((c) => _toInt(c['id']) == classId);
  final divMatch = _divisions.where((d) => _toInt(d['id']) == divId);
  final String className = classMatch.isNotEmpty
  ? (classMatch.first['name'] ?? 'Class $classId').toString()
      : (classId > 0 ? 'Class $classId' : 'Class -');
  final String divName = divMatch.isNotEmpty
  ? (divMatch.first['name'] ?? 'Div $divId').toString()
      : (divId > 0 ? 'Div $divId' : 'Div -');
  return '$className • Div $divName';
  }

  List get _filteredFees {
  final String q = _searchQuery.trim().toLowerCase();
  return _fees.where((fee) {
  if (_filterClassId != null && _feeClassId(fee) != _filterClassId) {
  return false;
  }
  if (_filterDivisionId != null &&
  _feeDivisionId(fee) != _filterDivisionId) {
  return false;
  }
  if (q.isEmpty) return true;
  final String name = (fee['name'] ?? '').toString().toLowerCase();
  final String student = _studentName(fee).toLowerCase();
  final String parent = _parentName(fee).toLowerCase();
  final String remarks = (fee['remarks'] ?? '').toString().toLowerCase();
  return name.contains(q) ||
  student.contains(q) ||
  parent.contains(q) ||
  remarks.contains(q);
  }).toList();
  }

  Future<void> _onAddFee() async {
  final Map<String, dynamic>? values = await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => _FeeFormDialog(
  title: 'Add Fee Collection',
  parents: _parents,
  students: _students,
  initialParentId: _filterParentId,
  initialStudentId: _filterStudentId,
  ),
  );
  if (values == null || !mounted) return;

  setState(() => _isLoading = true);
  try {
  final Map<String, dynamic> response =
  await _adminService.addFeeCollection(
  name: values['name'].toString(),
  description: values['description'].toString(),
  parentId: values['parent_id'] as int,
  studentId: values['student_id'] as int,
  amount: values['amount'] as double,
  paidStatus: values['paid_status'] as int,
  verifiedStatus: values['verified_status'] as int,
  remarks: values['remarks'].toString(),
  );
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  await _fetchFees(showLoader: true);
  if (!mounted) return;
  _showSnack(msg.isNotEmpty ? msg : 'Fee record added successfully.');
  } else {
  setState(() => _isLoading = false);
  _showSnack(msg.isNotEmpty ? msg : 'Failed to add fee record.');
  }
  } catch (e) {
  debugPrint('_onAddFee error: $e');
  if (!mounted) return;
  setState(() => _isLoading = false);
  _showSnack('Error adding fee record.');
  }
  }

  Future<void> _onEditFee(Map<String, dynamic> fee) async {
  final int id = _toInt(fee['id']);
  if (id <= 0 || _busyFeeIds.contains(id)) return;

  final Map<String, dynamic>? values = await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => _FeeFormDialog(
  title: 'Edit Fee Collection',
  parents: _parents,
  students: _students,
  initialName: (fee['name'] ?? '').toString(),
  initialDescription: (fee['description'] ?? '').toString(),
  initialParentId: _toInt(fee['parent_id']),
  initialStudentId: _toInt(fee['student_id']),
  initialAmount: _toDouble(fee['amount']),
  initialPaidStatus: _toInt(fee['paid_status']) == 1,
  initialVerifiedStatus: _toInt(fee['verified_status']) == 1,
  initialRemarks: (fee['remarks'] ?? '').toString(),
  ),
  );
  if (values == null || !mounted) return;

  setState(() => _busyFeeIds.add(id));
  try {
  final Map<String, dynamic> response =
  await _adminService.updateFeeCollection(
  feeId: id,
  name: values['name'].toString(),
  description: values['description'].toString(),
  parentId: values['parent_id'] as int,
  studentId: values['student_id'] as int,
  amount: values['amount'] as double,
  paidStatus: values['paid_status'] as int,
  verifiedStatus: values['verified_status'] as int,
  remarks: values['remarks'].toString(),
  );
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  await _fetchFees(showLoader: false);
  if (!mounted) return;
  _showSnack(msg.isNotEmpty ? msg : 'Fee record updated successfully.');
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to update fee record.');
  }
  } catch (e) {
  debugPrint('_onEditFee error: $e');
  if (mounted) _showSnack('Error updating fee record.');
  } finally {
  if (mounted) setState(() => _busyFeeIds.remove(id));
  }
  }

  Future<void> _onDeleteFee(Map<String, dynamic> fee) async {
  final int id = _toInt(fee['id']);
  if (id <= 0 || _busyFeeIds.contains(id)) return;

  final String name = (fee['name'] ?? 'Fee Record').toString();
  final bool? confirmed = await showDialog<bool>(
  context: context,
  builder: (ctx) => AlertDialog(
  title: const Text('Delete Fee Record'),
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

  setState(() => _busyFeeIds.add(id));
  try {
  final Map<String, dynamic> response =
  await _adminService.deleteFeeCollection(feeId: id);
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  setState(() {
  _fees = _fees.where((f) => _toInt(f['id']) != id).toList();
  if (_fees.isEmpty) {
  _errorMessage = 'No fee records found.';
  }
  });
  _showSnack(msg.isNotEmpty ? msg : 'Fee record deleted successfully.');
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to delete fee record.');
  }
  } catch (e) {
  debugPrint('_onDeleteFee error: $e');
  if (mounted) _showSnack('Error deleting fee record.');
  } finally {
  if (mounted) setState(() => _busyFeeIds.remove(id));
  }
  }

  void _clearFilters() {
  setState(() {
  _filterClassId = null;
  _filterDivisionId = null;
  _filterParentId = null;
  _filterStudentId = null;
  _filterPaidStatus = null;
  _filterVerifiedStatus = null;
  _searchQuery = '';
  });
  _fetchFees(showLoader: true);
  }

  void _showSnack(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text(message)),
  );
  }

  @override
  Widget build(BuildContext context) {
  final List visibleFees = _filteredFees;
  final List divisionOptions = _filterClassId == null
  ? _divisions
      : _divisions
      .where((d) => _toInt(d['class_id']) == _filterClassId)
      .toList();

  final double totalAmount = visibleFees.fold<double>(
  0,
  (sum, item) => sum + _toDouble(item['amount']),
  );

  final bool hasFilters = _filterClassId != null ||
  _filterDivisionId != null ||
  _filterParentId != null ||
  _filterStudentId != null ||
  _filterPaidStatus != null ||
  _filterVerifiedStatus != null ||
  _searchQuery.isNotEmpty;

  return Scaffold(
  appBar: AppBar(
  title: const Text('Fee Collection'),
  actions: [
  FilledButton.tonalIcon(
  onPressed: _isLoading ? null : _onAddFee,
  icon: const Icon(Icons.add, size: 18),
  label: const Text('Add'),
  ),
  const SizedBox(width: 4),
  IconButton(
  tooltip: 'Refresh',
  onPressed: _isLoading ? null : () => _fetchFees(showLoader: true),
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
  hintText: 'Search fee name, student, parent, or remarks',
  prefixIcon: Icon(Icons.search),
  border: OutlineInputBorder(),
  isDense: true,
  ),
  onChanged: (value) => setState(() => _searchQuery = value),
  ),
  const SizedBox(height: 8),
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
      : (val) => setState(() {
  _filterClassId = val;
  _filterDivisionId = null;
  }),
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
      : (val) => setState(() => _filterDivisionId = val),
  ),
  ),
  ],
  ),
  const SizedBox(height: 8),
  Row(
  children: [
  Expanded(
  child: DropdownButtonFormField<int?>(
  value: _filterPaidStatus,
  decoration: const InputDecoration(
  labelText: 'Paid Status',
  border: OutlineInputBorder(),
  isDense: true,
  ),
  items: const [
  DropdownMenuItem<int?>(value: null, child: Text('All')),
  DropdownMenuItem<int?>(value: 1, child: Text('Paid')),
  DropdownMenuItem<int?>(value: 0, child: Text('Unpaid')),
  ],
  onChanged: _isLoading
  ? null
      : (val) async {
  setState(() => _filterPaidStatus = val);
  await _fetchFees(showLoader: true);
  },
  ),
  ),
  const SizedBox(width: 8),
  Expanded(
  child: DropdownButtonFormField<int?>(
  value: _filterVerifiedStatus,
  decoration: const InputDecoration(
  labelText: 'Verified',
  border: OutlineInputBorder(),
  isDense: true,
  ),
  items: const [
  DropdownMenuItem<int?>(value: null, child: Text('All')),
  DropdownMenuItem<int?>(
  value: 1,
  child: Text('Verified'),
  ),
  DropdownMenuItem<int?>(
  value: 0,
  child: Text('Pending'),
  ),
  ],
  onChanged: _isLoading
  ? null
      : (val) async {
  setState(() => _filterVerifiedStatus = val);
  await _fetchFees(showLoader: true);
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
  Container(
  width: double.infinity,
  padding:
  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  decoration: BoxDecoration(
  color: Colors.indigo.withValues(alpha: 0.08),
  borderRadius: BorderRadius.circular(8),
  ),
  child: Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
  Text('Records: ${visibleFees.length}'),
  Text(
  'Total: ₹${totalAmount.toStringAsFixed(2)}',
  style: const TextStyle(fontWeight: FontWeight.bold),
  ),
  ],
  ),
  ),
  ],
  ),
  ),
  Expanded(
  child: _isLoading
  ? const Center(child: CircularProgressIndicator())
      : visibleFees.isEmpty
  ? Center(
  child: Padding(
  padding: const EdgeInsets.all(24),
  child: Text(
  _errorMessage ?? 'No fee records found.',
  textAlign: TextAlign.center,
  style: const TextStyle(color: Colors.grey),
  ),
  ),
  )
      : ListView.separated(
  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
  itemCount: visibleFees.length,
  separatorBuilder: (_, __) => const SizedBox(height: 8),
  itemBuilder: (context, index) {
  final fee = visibleFees[index];
  final int id = _toInt(fee['id']);
  final bool isBusy = _busyFeeIds.contains(id);
  final bool isPaid = _toInt(fee['paid_status']) == 1;
  final bool isVerified =
  _toInt(fee['verified_status']) == 1;
  final double amount = _toDouble(fee['amount']);
  final String remarks =
  (fee['remarks'] ?? '').toString().trim();

  return Card(
  child: ListTile(
  leading: CircleAvatar(
  backgroundColor: (isPaid
  ? Colors.green
      : Colors.orange)
      .withValues(alpha: 0.14),
  child: Icon(
  Icons.receipt_long_outlined,
  color: isPaid ? Colors.green : Colors.orange,
  ),
  ),
  title: Text(
  '${fee['name'] ?? 'Fee'} • ₹${amount.toStringAsFixed(2)}',
  style: const TextStyle(
  fontWeight: FontWeight.w600,
  ),
  ),
  subtitle: Text(
  '${_studentName(fee)} (${_classDivisionLabel(fee)})\n'
  'Parent: ${_parentName(fee)} • '
  '${isPaid ? 'Paid' : 'Unpaid'} • '
  '${isVerified ? 'Verified' : 'Pending'}'
  '${remarks.isNotEmpty ? '\n$remarks' : ''}',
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
  onPressed: () => _onEditFee(fee),
  ),
  IconButton(
  tooltip: 'Delete',
  icon: const Icon(
  Icons.delete_outline,
  color: Colors.redAccent,
  ),
  onPressed: () => _onDeleteFee(fee),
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

class _FeeFormDialog extends StatefulWidget {
  final String title;
  final List parents;
  final List students;
  final String initialName;
  final String initialDescription;
  final int? initialParentId;
  final int? initialStudentId;
  final double initialAmount;
  final bool initialPaidStatus;
  final bool initialVerifiedStatus;
  final String initialRemarks;

  const _FeeFormDialog({
    required this.title,
    required this.parents,
    required this.students,
    this.initialName = '',
    this.initialDescription = '',
    this.initialParentId,
    this.initialStudentId,
    this.initialAmount = 0,
    this.initialPaidStatus = true,
    this.initialVerifiedStatus = false,
    this.initialRemarks = '',
  });

  @override
  State<_FeeFormDialog> createState() => _FeeFormDialogState();
}

class _FeeFormDialogState extends State<_FeeFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _amountController;
  late final TextEditingController _remarksController;

  int? _parentId;
  int? _studentId;
  late bool _paidStatus;
  late bool _verifiedStatus;

  int _toInt(dynamic raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.tryParse((raw ?? '').toString()) ?? 0;
  }

  List get _studentsForParent {
    if (_parentId == null) return widget.students;
    final matching = widget.students
        .where((s) => _toInt(s['parent_id']) == _parentId)
        .toList();
    return matching.isNotEmpty ? matching : widget.students;
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _descController = TextEditingController(text: widget.initialDescription);
    _amountController = TextEditingController(
      text: widget.initialAmount > 0 ? widget.initialAmount.toString() : '',
    );
    _remarksController = TextEditingController(text: widget.initialRemarks);
    _paidStatus = widget.initialPaidStatus;
    _verifiedStatus = widget.initialVerifiedStatus;

    final parentIds = widget.parents.map((p) => _toInt(p['id'])).toSet();
    _parentId =
    (widget.initialParentId != null && parentIds.contains(widget.initialParentId))
        ? widget.initialParentId
        : (widget.parents.isNotEmpty ? _toInt(widget.parents.first['id']) : 1);

    final studentIds =
    _studentsForParent.map((s) => _toInt(s['id'])).toSet();
    _studentId = (widget.initialStudentId != null &&
        studentIds.contains(widget.initialStudentId))
        ? widget.initialStudentId
        : (_studentsForParent.isNotEmpty
        ? _toInt(_studentsForParent.first['id'])
        : 1);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _amountController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final double amount = double.tryParse(_amountController.text.trim()) ?? 0;

    Navigator.of(context).pop({
      'name': _nameController.text.trim(),
      'description': _descController.text.trim(),
      'parent_id': _parentId ?? 1,
      'student_id': _studentId ?? 1,
      'amount': amount,
      'paid_status': _paidStatus ? 1 : 0,
      'verified_status': _verifiedStatus ? 1 : 0,
      'remarks': _remarksController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final students = _studentsForParent;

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
                  labelText: 'Fee Name',
                  hintText: 'e.g. Term 1 Fee',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Enter fee name' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'e.g. Tuition fee',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              if (widget.parents.isNotEmpty)
                DropdownButtonFormField<int>(
                  value: widget.parents.any((p) => _toInt(p['id']) == _parentId)
                      ? _parentId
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
                        (p['name'] ?? 'Parent').toString(),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _parentId = val;
                      final nextStudents = _studentsForParent;
                      _studentId = nextStudents.isNotEmpty
                          ? _toInt(nextStudents.first['id'])
                          : null;
                    });
                  },
                ),
              const SizedBox(height: 10),
              if (students.isNotEmpty)
                DropdownButtonFormField<int>(
                  value: students.any((s) => _toInt(s['id']) == _studentId)
                      ? _studentId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Student',
                    border: OutlineInputBorder(),
                  ),
                  items: students
                      .map(
                        (s) => DropdownMenuItem<int>(
                      value: _toInt(s['id']),
                      child: Text(
                        (s['name'] ?? 'Student').toString(),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                      .toList(),
                  onChanged: (val) => setState(() => _studentId = val),
                ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _amountController,
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₹ ',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final parsed = double.tryParse((v ?? '').trim());
                  if (parsed == null || parsed <= 0) return 'Enter valid amount';
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _remarksController,
                decoration: const InputDecoration(
                  labelText: 'Remarks',
                  hintText: 'e.g. Paid via UPI',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Paid Status'),
                value: _paidStatus,
                onChanged: (val) => setState(() => _paidStatus = val),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Verified Status'),
                value: _verifiedStatus,
                onChanged: (val) => setState(() => _verifiedStatus = val),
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