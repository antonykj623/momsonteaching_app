import 'package:flutter/material.dart';

import '../../data/admin_model/class_models_entity.dart';
import '../../data/services/AdminServices.dart';

class AttendanceListScreenAdmin extends StatefulWidget {
  final AdminService? adminService;
  final int? initialClassId;
  final int? initialDivisionId;
  final DateTime? initialDate;

  const AttendanceListScreenAdmin({
    super.key,
    this.adminService,
    this.initialClassId,
    this.initialDivisionId,
    this.initialDate,
  });

  @override
  State<AttendanceListScreenAdmin> createState() => _AttendanceListScreenState();
}

class _AttendanceListScreenState extends State<AttendanceListScreenAdmin> {
  late final AdminService _adminService;

  bool _isLoadingFilters = false;
  bool _isLoadingAttendance = false;
  String? _errorMessage;

  List<dynamic> _classes = const [];
  List<dynamic> _divisions = const [];
  int? _selectedClassId;
  int? _selectedDivisionId;
  late DateTime _selectedDate;

  List _records = const [];
  String _statusFilter = 'all'; // all | present | absent | late

  @override
  void initState() {
  super.initState();
  _adminService = widget.adminService ?? AdminService();
  _selectedClassId = widget.initialClassId;
  _selectedDivisionId = widget.initialDivisionId;
  _selectedDate = widget.initialDate ?? DateTime.now();

  WidgetsBinding.instance.addPostFrameCallback((_) {
  if (mounted) {
  _loadFiltersAndAttendance();
  }
  });
  }

  String _formatYmd(DateTime date) {
  final String y = date.year.toString().padLeft(4, '0');
  final String m = date.month.toString().padLeft(2, '0');
  final String d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
  }

  bool _isSuccessFlag(dynamic raw) {
  return raw == true ||
  raw == 1 ||
  raw?.toString().toLowerCase() == 'true';
  }

  int _toInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse((value ?? '').toString()) ?? fallback;
  }

  T? _safeRead<T>(dynamic target, T? Function(dynamic d) reader) {
  if (target == null) return null;
  try {
  return reader(target);
  } on NoSuchMethodError {
  return null;
  }
  }

  Future<void> _loadFiltersAndAttendance() async {
  setState(() {
  _isLoadingFilters = true;
  _errorMessage = null;
  });

  try {
  final results = await Future.wait([
  _adminService.getSchoolClasses(),
  _adminService.getDivisions(),
  ]);

  if (!mounted) return;

  final ClassModelsEntity classEntity = results[0] as ClassModelsEntity;
  final Map<String, dynamic> divisionRes =
  results[1] as Map<String, dynamic>;

  final List<dynamic> rawClasses =
  (_safeRead(classEntity, (d) => d.data) as List<dynamic>?) ?? const [];
  final List parsedClasses = [];
  for (final row in rawClasses) {
  if (row is Map<String, dynamic>) {
  parsedClasses.add(row);
  } else if (row is Map) {
  parsedClasses.add(Map<String, dynamic>.from(row));
  } else {
  final int? id = int.tryParse('${_safeRead(row, (d) => d.id) ?? ''}');
  final String name = '${_safeRead(row, (d) => d.name) ?? ''}'.trim();
  if (id != null) {
  parsedClasses.add({'id': id, 'name': name.isEmpty ? 'Class $id' : name});
  }
  }
  }

  final dynamic rawDivisions = divisionRes['data'];
  final List parsedDivisions = [];
  if (rawDivisions is List) {
  for (final row in rawDivisions) {
  if (row is Map<String, dynamic>) {
  parsedDivisions.add(row);
  } else if (row is Map) {
  parsedDivisions.add(Map<String, dynamic>.from(row));
  }
  }
  }

  int? classId = _selectedClassId;
  if (classId == null && parsedClasses.isNotEmpty) {
  classId = _toInt(parsedClasses.first['id'], fallback: 1);
  }

  final List divisionsForClass = classId == null
  ? parsedDivisions
      : parsedDivisions
      .where((d) => _toInt(d['class_id']) == classId)
      .toList();

  int? divisionId = _selectedDivisionId;
  final bool divisionValid = divisionsForClass
      .any((d) => _toInt(d['id']) == divisionId);
  if (!divisionValid) {
  divisionId = divisionsForClass.isNotEmpty
  ? _toInt(divisionsForClass.first['id'], fallback: 1)
      : (parsedDivisions.isNotEmpty
  ? _toInt(parsedDivisions.first['id'], fallback: 1)
      : 1);
  }

  setState(() {
  _classes = parsedClasses;
  _divisions = parsedDivisions;
  _selectedClassId = classId ?? 1;
  _selectedDivisionId = divisionId ?? 1;
  _isLoadingFilters = false;
  });

  await _fetchAttendance();
  } catch (e) {
  debugPrint('_loadFiltersAndAttendance error: $e');
  if (!mounted) return;
  setState(() {
  _isLoadingFilters = false;
  _selectedClassId ??= 1;
  _selectedDivisionId ??= 1;
  });
  await _fetchAttendance();
  }
  }

  Future<void> _fetchAttendance() async {
  final int classId = _selectedClassId ?? 1;
  final int divisionId = _selectedDivisionId ?? 1;
  final String createdAt = _formatYmd(_selectedDate);

  setState(() {
  _isLoadingAttendance = true;
  _errorMessage = null;
  });

  try {
  final Map<String, dynamic> response = await _adminService.getAttendanceList(
  classId: classId,
  divisionId: divisionId,
  createdAt: createdAt,
  );

  if (!mounted) return;

  final bool success = _isSuccessFlag(response['success']);
  final String message = (response['message'] ?? '').toString().trim();
  final dynamic rawData = response['data'];

  final List parsed = [];
  if (rawData is List) {
  for (final row in rawData) {
  if (row is Map<String, dynamic>) {
  parsed.add(row);
  } else if (row is Map) {
  parsed.add(Map<String, dynamic>.from(row));
  }
  }
  }

  setState(() {
  _records = parsed;
  _isLoadingAttendance = false;
  if (parsed.isEmpty) {
  _errorMessage = (!success && message.isNotEmpty)
  ? message
      : 'No attendance records found for $createdAt.';
  }
  });
  } catch (e) {
  debugPrint('_fetchAttendance error: $e');
  if (!mounted) return;
  setState(() {
  _records = const [];
  _isLoadingAttendance = false;
  _errorMessage = 'Failed to load attendance.';
  });
  }
  }

  Future<void> _pickDate() async {
  final DateTime? picked = await showDatePicker(
  context: context,
  initialDate: _selectedDate,
  firstDate: DateTime(2020),
  lastDate: DateTime(2035),
  );
  if (picked == null || !mounted) return;

  setState(() => _selectedDate = picked);
  await _fetchAttendance();
  }

  String _statusLabel(Map<String, dynamic> item) {
  if (_toInt(item['present']) == 1) return 'Present';
  if (_toInt(item['late']) == 1) return 'Late';
  if (_toInt(item['absent']) == 1) return 'Absent';
  return 'Unknown';
  }

  Color _statusColor(String status) {
  switch (status) {
  case 'Present':
  return Colors.green;
  case 'Late':
  return Colors.orange;
  case 'Absent':
  return Colors.redAccent;
  default:
  return Colors.grey;
  }
  }

  List get _filteredRecords {
  switch (_statusFilter) {
  case 'present':
  return _records.where((r) => _toInt(r['present']) == 1).toList();
  case 'absent':
  return _records.where((r) => _toInt(r['absent']) == 1).toList();
  case 'late':
  return _records.where((r) => _toInt(r['late']) == 1).toList();
  default:
  return _records;
  }
  }

  List get _divisionsForSelectedClass {
  if (_selectedClassId == null) return _divisions;
  final List matching = _divisions
      .where((d) => _toInt(d['class_id']) == _selectedClassId)
      .toList();
  return matching.isNotEmpty ? matching : _divisions;
  }

  @override
  Widget build(BuildContext context) {
  final int presentCount =
  _records.where((r) => _toInt(r['present']) == 1).length;
  final int absentCount =
  _records.where((r) => _toInt(r['absent']) == 1).length;
  final int lateCount = _records.where((r) => _toInt(r['late']) == 1).length;

  final List visibleRecords = _filteredRecords;
  final List divisionOptions =
  _divisionsForSelectedClass;

  return Scaffold(
  appBar: AppBar(
  title: const Text('Attendance List'),
  actions: [
  IconButton(
  tooltip: 'Refresh',
  onPressed: _isLoadingAttendance ? null : _fetchAttendance,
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
  Row(
  children: [
  Expanded(
  child: DropdownButtonFormField<int>(
  value: _classes.any(
  (c) => _toInt(c['id']) == _selectedClassId,
  )
  ? _selectedClassId
      : null,
  decoration: const InputDecoration(
  labelText: 'Class',
  border: OutlineInputBorder(),
  isDense: true,
  ),
  items: _classes.isNotEmpty
  ? _classes
      .map(
  (c) => DropdownMenuItem<int>(
  value: _toInt(c['id']),
  child: Text(
  (c['name'] ?? 'Class ${c['id']}').toString(),
  ),
  ),
  )
      .toList()
      : [
  DropdownMenuItem<int>(
  value: _selectedClassId ?? 1,
  child: Text('Class ${_selectedClassId ?? 1}'),
  ),
  ],
  onChanged: (_isLoadingFilters || _isLoadingAttendance)
  ? null
      : (int? value) async {
  if (value == null) return;
  final matchingDivs = _divisions
      .where((d) => _toInt(d['class_id']) == value)
      .toList();
  setState(() {
  _selectedClassId = value;
  _selectedDivisionId = matchingDivs.isNotEmpty
  ? _toInt(matchingDivs.first['id'])
      : 1;
  });
  await _fetchAttendance();
  },
  ),
  ),
  const SizedBox(width: 10),
  Expanded(
  child: DropdownButtonFormField<int>(
  value: divisionOptions.any(
  (d) => _toInt(d['id']) == _selectedDivisionId,
  )
  ? _selectedDivisionId
      : null,
  decoration: const InputDecoration(
  labelText: 'Division',
  border: OutlineInputBorder(),
  isDense: true,
  ),
  items: divisionOptions.isNotEmpty
  ? divisionOptions
      .map(
  (d) => DropdownMenuItem<int>(
  value: _toInt(d['id']),
  child: Text(
  (d['name'] ?? 'Div ${d['id']}').toString(),
  ),
  ),
  )
      .toList()
      : [
  DropdownMenuItem<int>(
  value: _selectedDivisionId ?? 1,
  child: Text('Div ${_selectedDivisionId ?? 1}'),
  ),
  ],
  onChanged: (_isLoadingFilters || _isLoadingAttendance)
  ? null
      : (int? value) async {
  if (value == null) return;
  setState(() => _selectedDivisionId = value);
  await _fetchAttendance();
  },
  ),
  ),
  ],
  ),
  const SizedBox(height: 10),
  InkWell(
  onTap: _isLoadingAttendance ? null : _pickDate,
  borderRadius: BorderRadius.circular(8),
  child: InputDecorator(
  decoration: const InputDecoration(
  labelText: 'Date (create_at)',
  prefixIcon: Icon(Icons.calendar_today),
  border: OutlineInputBorder(),
  isDense: true,
  ),
  child: Text(_formatYmd(_selectedDate)),
  ),
  ),
  const SizedBox(height: 10),
  Row(
  children: [
  _SummaryChip(
  label: 'Present',
  count: presentCount,
  color: Colors.green,
  ),
  const SizedBox(width: 8),
  _SummaryChip(
  label: 'Absent',
  count: absentCount,
  color: Colors.redAccent,
  ),
  const SizedBox(width: 8),
  _SummaryChip(
  label: 'Late',
  count: lateCount,
  color: Colors.orange,
  ),
  ],
  ),
  const SizedBox(height: 8),
  SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: Row(
  children: [
  _filterChip('all', 'All (${_records.length})'),
  const SizedBox(width: 8),
  _filterChip('present', 'Present ($presentCount)'),
  const SizedBox(width: 8),
  _filterChip('absent', 'Absent ($absentCount)'),
  const SizedBox(width: 8),
  _filterChip('late', 'Late ($lateCount)'),
  ],
  ),
  ),
  ],
  ),
  ),
  Expanded(
  child: _isLoadingAttendance
  ? const Center(child: CircularProgressIndicator())
      : visibleRecords.isEmpty
  ? Center(
  child: Padding(
  padding: const EdgeInsets.all(24),
  child: Text(
  _errorMessage ?? 'No attendance records found.',
  textAlign: TextAlign.center,
  style: const TextStyle(color: Colors.grey),
  ),
  ),
  )
      : ListView.separated(
  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
  itemCount: visibleRecords.length,
  separatorBuilder: (_, __) => const SizedBox(height: 8),
  itemBuilder: (BuildContext context, int index) {
  final Map<String, dynamic> item = visibleRecords[index];
  final Map<String, dynamic> student = item['student'] is Map
  ? Map<String, dynamic>.from(item['student'] as Map)
      : const {};
  final Map<String, dynamic> schoolClass =
  item['school_class'] is Map
  ? Map<String, dynamic>.from(
  item['school_class'] as Map,
  )
      : const {};
  final Map<String, dynamic> division =
  item['division'] is Map
  ? Map<String, dynamic>.from(
  item['division'] as Map,
  )
      : const {};

  final String studentName =
  (student['name'] ?? 'Student #${item['student_id'] ?? ''}').toString().trim();
  final String className =
  (schoolClass['name'] ?? 'Class ${item['class_id'] ?? ''}').toString().trim();
  final String divisionName =
  (division['name'] ?? 'Div ${item['division_id'] ?? ''}').toString().trim();
  final String createdAt =
  (item['created_at'] ?? '').toString();
  final String dateOnly = createdAt.length >= 10
  ? createdAt.substring(0, 10)
      : createdAt;

  final String status = _statusLabel(item);
  final Color color = _statusColor(status);

  return Card(
  child: ListTile(
  leading: CircleAvatar(
  backgroundColor: color.withValues(alpha: 0.14),
  child: Text(
  studentName.isNotEmpty
  ? studentName[0].toUpperCase()
      : '?',
  style: TextStyle(
  color: color,
  fontWeight: FontWeight.bold,
  ),
  ),
  ),
  title: Text(
  studentName,
  style: const TextStyle(
  fontWeight: FontWeight.w600,
  ),
  ),
  subtitle: Text(
  '$className • Div $divisionName'
  '${dateOnly.isNotEmpty ? ' • $dateOnly' : ''}',
  ),
  trailing: Chip(
  label: Text(
  status,
  style: TextStyle(
  color: color,
  fontWeight: FontWeight.w600,
  ),
  ),
  backgroundColor: color.withValues(alpha: 0.12),
  side: BorderSide.none,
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

  Widget _filterChip(String value, String label) {
  return ChoiceChip(
  label: Text(label),
  selected: _statusFilter == value,
  onSelected: (_) => setState(() => _statusFilter = value),
  );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _SummaryChip({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.30)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$label: ',
              style: TextStyle(color: color, fontSize: 12),
            ),
            Text(
              count.toString(),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}