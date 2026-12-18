import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/services/superadminservices.dart';
import '../../data/super_admin_model/class_list_entity.dart';
import '../../data/super_admin_model/division_list_entity.dart';
import '../../data/super_admin_model/s_admin_attendance_report_entity.dart';
import '../../data/super_admin_model/teachers_list_entity.dart';
import '../../data/super_admin_model/working_hour_report_entity.dart';

enum SuperAdminSection {
  attendanceReport,
  teacherWorkingReport,
  adminList,
  feePaymentReport,
}

enum AttendanceStatus { present, absent, late, unknown }

class SuperAdminDashboardScreen extends StatefulWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  State<SuperAdminDashboardScreen> createState() =>
      _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState extends State<SuperAdminDashboardScreen> {
  final Superadminservices _superAdminServices = Superadminservices();

  SuperAdminSection _activeSection = SuperAdminSection.attendanceReport;

  late final List<int> _yearOptions;
  late int _selectedYear;
  late int _selectedMonth; // 1..12 (no All Months option)
  String _searchQuery = '';
  String _adminStatusFilter = 'All'; // All, Active, Inactive
  String _feeStatusFilter = 'All'; // All, Paid, Partial, Pending

  // Attendance date, class, division, and report state
  DateTime _selectedAttendanceDate = DateTime.now();
  List<ClassListData> _classList = [];
  List<DivisionListData> _divisionList = [];
  ClassListData? _selectedClass;
  DivisionListData? _selectedDivision;
  bool _isLoadingClasses = false;
  bool _isLoadingDivisions = false;
  bool _isSubmittingAttendance = false;
  String? _attendanceErrorMessage;
  String? _lastAttendanceQuerySummary;
  List<dynamic> _attendanceRecords = [];

  // Teacher's working report state
  List<dynamic> _teacherList = [];
  dynamic _selectedTeacher;
  bool _isLoadingTeachers = false;
  String? _teachersErrorMessage;
  bool _isSubmittingWorkingHours = false;
  String? _workingHoursErrorMessage;
  String? _lastWorkingHoursQuerySummary;
  List<dynamic> _workingHourRecords = [];

  // Admin list state (user_type = 2)
  List<dynamic> _adminList = [];
  bool _isLoadingAdmins = false;
  bool _hasLoadedAdmins = false;
  String? _adminsErrorMessage;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    final int currentYear = now.year;
    final int startYear = currentYear - 1;
    final int endYear = currentYear + 5;
    _yearOptions = List.generate(
      endYear - startYear + 1,
          (index) => startYear + index,
    );
    _selectedYear = _yearOptions.contains(currentYear)
        ? currentYear
        : _yearOptions.first;
    _selectedMonth = now.month;
    _selectedAttendanceDate = DateTime(now.year, now.month, now.day);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _fetchClassesAndDivisions();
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

  int _toIntFlag(dynamic value) {
    if (value is int) return value;
    if (value is bool) return value ? 1 : 0;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString().trim() ?? '') ?? 0;
  }

  DateTime? _parseIsoDate(dynamic value) {
    final String raw = (value ?? '').toString().trim();
    if (raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }

  String _classId(ClassListData item) {
    return (_safeRead(item, (d) => d.id) ?? '').toString();
  }

  String _className(ClassListData item) {
    final String name = (_safeRead(item, (d) => d.name) ??
        _safeRead(item, (d) => d.title) ??
        '')
        .toString()
        .trim();
    return name.isNotEmpty ? name : 'Class #${_classId(item)}';
  }

  String _divisionId(DivisionListData item) {
    return (_safeRead(item, (d) => d.id) ?? '').toString();
  }

  String _divisionName(DivisionListData item) {
    final String name = (_safeRead(item, (d) => d.name) ??
        _safeRead(item, (d) => d.title) ??
        '')
        .toString()
        .trim();
    return name.isNotEmpty ? name : 'Division #${_divisionId(item)}';
  }

  String _teacherId(dynamic item) {
    if (item is Map) return (item['id'] ?? '').toString();
    return (_safeRead(item, (d) => d.id) ?? '').toString();
  }

  String _teacherName(dynamic item) {
    if (item is Map) {
      final String name = (item['name'] ?? '').toString().trim();
      return name.isNotEmpty ? name : 'Teacher #${_teacherId(item)}';
    }
    final String name = (_safeRead(item, (d) => d.name) ?? '').toString().trim();
    return name.isNotEmpty ? name : 'Teacher #${_teacherId(item)}';
  }

  String _teacherSubtitle(dynamic item) {
    final String email = (item is Map
        ? (item['email'] ?? '')
        : (_safeRead(item, (d) => d.email) ?? ''))
        .toString()
        .trim();
    final String mobile = (item is Map
        ? (item['mobile'] ?? '')
        : (_safeRead(item, (d) => d.mobile) ?? ''))
        .toString()
        .trim();
    return [email, mobile].where((s) => s.isNotEmpty).join(' • ');
  }

  String _adminId(dynamic item) {
    if (item is Map) return (item['id'] ?? '').toString();
    return (_safeRead(item, (d) => d.id) ?? '').toString();
  }

  String _adminName(dynamic item) {
    if (item is Map) {
      final String name = (item['name'] ?? '').toString().trim();
      return name.isNotEmpty ? name : 'Admin #${_adminId(item)}';
    }
    final String name = (_safeRead(item, (d) => d.name) ?? '').toString().trim();
    return name.isNotEmpty ? name : 'Admin #${_adminId(item)}';
  }

  String _adminSubtitle(dynamic item) {
    final String email = (item is Map
        ? (item['email'] ?? '')
        : (_safeRead(item, (d) => d.email) ?? ''))
        .toString()
        .trim();
    final String mobile = (item is Map
        ? (item['mobile'] ?? '')
        : (_safeRead(item, (d) => d.mobile) ?? ''))
        .toString()
        .trim();
    return [email, mobile].where((s) => s.isNotEmpty).join(' • ');
  }

  bool _isAdminActive(dynamic item) {
    final dynamic raw = item is Map
        ? (item['status'] ?? item['is_active'] ?? 1)
        : (_safeRead(item, (d) => d.status) ?? 1);
    if (raw is bool) return raw;
    if (raw is num) return raw != 0;
    final String normalized = raw.toString().trim().toLowerCase();
    if (normalized == '0' || normalized == 'inactive' || normalized == 'false') {
      return false;
    }
    return true;
  }

  AttendanceStatus _recordAttendanceStatus(dynamic row) {
    final int present = row is Map
        ? _toIntFlag(row['present'])
        : _toIntFlag(_safeRead(row, (d) => d.present));
    final int absent = row is Map
        ? _toIntFlag(row['absent'])
        : _toIntFlag(_safeRead(row, (d) => d.absent));
    final int late = row is Map
        ? _toIntFlag(row['late'])
        : _toIntFlag(_safeRead(row, (d) => d.late));

    if (present == 1) return AttendanceStatus.present;
    if (absent == 1) return AttendanceStatus.absent;
    if (late == 1) return AttendanceStatus.late;
    return AttendanceStatus.unknown;
  }

  String _attendanceStatusLabel(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return 'Present';
      case AttendanceStatus.absent:
        return 'Absent';
      case AttendanceStatus.late:
        return 'Late';
      case AttendanceStatus.unknown:
        return 'Unknown';
    }
  }

  String _recordStudentName(dynamic row) {
    if (row is Map) {
      final dynamic student = row['student'];
      if (student is Map) {
        final String name = (student['name'] ?? '').toString().trim();
        if (name.isNotEmpty) return name;
      }
      final int studentId = _toIntFlag(row['student_id']);
      return studentId > 0 ? 'Student #$studentId' : 'Unassigned Student';
    }

    final dynamic student = _safeRead(row, (d) => d.student);
    final String nestedName =
    (_safeRead(student, (d) => d.name) ?? '').toString().trim();
    if (nestedName.isNotEmpty) return nestedName;

    final int studentId = _toIntFlag(_safeRead(row, (d) => d.studentId));
    return studentId > 0 ? 'Student #$studentId' : 'Unassigned Student';
  }

  String _recordDate(dynamic row) {
    final String raw = (row is Map
        ? (row['created_at'] ?? row['date'] ?? '')
        : (_safeRead(row, (d) => d.createdAt) ??
        _safeRead(row, (d) => d.date) ??
        ''))
        .toString()
        .trim();
    if (raw.isEmpty) return '';

    final DateTime? parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return DateFormat('dd MMM yyyy, hh:mm a').format(parsed.toLocal());
  }

  String _recordClassDivisionMeta(dynamic row) {
    String classLabel = '';
    String divLabel = '';

    if (row is Map) {
      final dynamic cls = row['school_class'];
      final dynamic div = row['division'];
      if (cls is Map) classLabel = (cls['name'] ?? '').toString().trim();
      if (div is Map) divLabel = (div['name'] ?? '').toString().trim();
    } else {
      final dynamic cls = _safeRead(row, (d) => d.schoolClass);
      final dynamic div = _safeRead(row, (d) => d.division);
      classLabel = (_safeRead(cls, (d) => d.name) ?? '').toString().trim();
      divLabel = (_safeRead(div, (d) => d.name) ?? '').toString().trim();
    }

    final List<String> parts = [
      if (classLabel.isNotEmpty) 'Class $classLabel',
      if (divLabel.isNotEmpty) 'Div $divLabel',
      if (_recordDate(row).isNotEmpty) _recordDate(row),
    ];
    return parts.join(' • ');
  }

  String _workingHourDescription(dynamic row) {
    final String desc = (row is Map
        ? (row['description'] ?? '')
        : (_safeRead(row, (d) => d.description) ?? ''))
        .toString()
        .trim();
    return desc.isNotEmpty ? desc : 'Working Session';
  }

  String _workingHourRemarks(dynamic row) {
    return (row is Map
        ? (row['remarks'] ?? '')
        : (_safeRead(row, (d) => d.remarks) ?? ''))
        .toString()
        .trim();
  }

  double _workingHourDurationHours(dynamic row) {
    final DateTime? start = row is Map
        ? _parseIsoDate(row['start_time'])
        : _parseIsoDate(_safeRead(row, (d) => d.startTime));
    final DateTime? end = row is Map
        ? _parseIsoDate(row['end_time'])
        : _parseIsoDate(_safeRead(row, (d) => d.endTime));

    if (start == null || end == null || !end.isAfter(start)) return 0.0;
    return end.difference(start).inMinutes / 60.0;
  }

  String _workingHourMeta(dynamic row) {
    String classLabel = '';
    String divLabel = '';

    if (row is Map) {
      final dynamic cls = row['school_class'];
      final dynamic div = row['division'];
      if (cls is Map) classLabel = (cls['name'] ?? '').toString().trim();
      if (div is Map) divLabel = (div['name'] ?? '').toString().trim();
    } else {
      final dynamic cls = _safeRead(row, (d) => d.schoolClass);
      final dynamic div = _safeRead(row, (d) => d.division);
      classLabel = (_safeRead(cls, (d) => d.name) ?? '').toString().trim();
      divLabel = (_safeRead(div, (d) => d.name) ?? '').toString().trim();
    }

    final DateTime? start = row is Map
        ? _parseIsoDate(row['start_time'])
        : _parseIsoDate(_safeRead(row, (d) => d.startTime));
    final DateTime? end = row is Map
        ? _parseIsoDate(row['end_time'])
        : _parseIsoDate(_safeRead(row, (d) => d.endTime));

    final String timeRange = (start != null && end != null)
        ? '${DateFormat('dd MMM, hh:mm a').format(start)} - ${DateFormat('hh:mm a').format(end)}'
        : '';

    final List<String> parts = [
      if (classLabel.isNotEmpty) 'Class $classLabel',
      if (divLabel.isNotEmpty) 'Div $divLabel',
      if (timeRange.isNotEmpty) timeRange,
    ];
    return parts.join(' • ');
  }

  Future<void> _fetchClassesAndDivisions() async {
    setState(() {
      _isLoadingClasses = true;
      _selectedClass = null;
      _selectedDivision = null;
      _classList = [];
      _divisionList = [];
    });

    try {
      final ClassListEntity entity =
      await _superAdminServices.getSchoolClasses();
      final List<ClassListData> classes =
          (_safeRead(entity, (d) => d.data) as List<dynamic>?)
              ?.whereType<ClassListData>()
              .toList() ??
              const [];

      if (!mounted) return;

      final ClassListData? firstClass =
      classes.isNotEmpty ? classes.first : null;

      setState(() {
        _classList = classes;
        _selectedClass = firstClass;
        _isLoadingClasses = false;
      });

      if (firstClass != null) {
        await _fetchDivisionsByClass(_classId(firstClass));
      }
    } catch (e) {
      debugPrint('_fetchClassesAndDivisions error: $e');
      if (mounted) {
        setState(() => _isLoadingClasses = false);
      }
    }
  }

  Future<void> _fetchDivisionsByClass(String classId) async {
    if (classId.trim().isEmpty) return;

    setState(() {
      _isLoadingDivisions = true;
      _selectedDivision = null;
      _divisionList = [];
    });

    try {
      final DivisionListEntity entity =
      await _superAdminServices.getDivisionsByClass(classId);
      final List<DivisionListData> divisions =
          (_safeRead(entity, (d) => d.data) as List<dynamic>?)
              ?.whereType<DivisionListData>()
              .toList() ??
              const [];

      if (!mounted) return;

      setState(() {
        _divisionList = divisions;
        _selectedDivision = divisions.isNotEmpty ? divisions.first : null;
        _isLoadingDivisions = false;
      });
    } catch (e) {
      debugPrint('_fetchDivisionsByClass error: $e');
      if (mounted) {
        setState(() => _isLoadingDivisions = false);
      }
    }
  }

  Future<void> _fetchTeachers() async {
    setState(() {
      _isLoadingTeachers = true;
      _teachersErrorMessage = null;
    });

    try {
      final TeachersListEntity entity =
      await _superAdminServices.getTeachersByType(userType: 3);
      final List<dynamic> teachers =
          (_safeRead(entity, (d) => d.data) as List<dynamic>?) ?? const [];

      if (!mounted) return;

      dynamic matchingSelection;
      if (_selectedTeacher != null) {
        final String selectedId = _teacherId(_selectedTeacher);
        for (final t in teachers) {
          if (_teacherId(t) == selectedId) {
            matchingSelection = t;
            break;
          }
        }
      }

      setState(() {
        _teacherList = List<dynamic>.from(teachers);
        _selectedTeacher =
            matchingSelection ?? (teachers.isNotEmpty ? teachers.first : null);
        _isLoadingTeachers = false;
        if (teachers.isEmpty) {
          _teachersErrorMessage = 'No teachers found.';
        }
      });
    } catch (e) {
      debugPrint('_fetchTeachers error: $e');
      if (!mounted) return;
      setState(() {
        _isLoadingTeachers = false;
        _teachersErrorMessage = 'Failed to load teachers.';
      });
    }
  }

  Future<void> _fetchAdmins() async {
    setState(() {
      _isLoadingAdmins = true;
      _adminsErrorMessage = null;
    });

    try {
      final TeachersListEntity entity =
      await _superAdminServices.getAdminByType(userType: 2);
      final List<dynamic> admins =
          (_safeRead(entity, (d) => d.data) as List<dynamic>?) ?? const [];

      if (!mounted) return;
      setState(() {
        _adminList = List<dynamic>.from(admins);
        _hasLoadedAdmins = true;
        _isLoadingAdmins = false;
        if (admins.isEmpty) {
          _adminsErrorMessage = 'No admin accounts found.';
        }
      });
    } catch (e) {
      debugPrint('_fetchAdmins error: $e');
      if (!mounted) return;
      setState(() {
        _hasLoadedAdmins = true;
        _isLoadingAdmins = false;
        _adminsErrorMessage = 'Failed to load admin accounts.';
      });
    }
  }

  Future<void> _pickAttendanceDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedAttendanceDate,
      firstDate: DateTime(now.year - 5, 1, 1),
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedAttendanceDate =
            DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _submitAttendanceFilter() async {
    final ClassListData? cls = _selectedClass;
    final DivisionListData? div = _selectedDivision;

    if (cls == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a class.')),
      );
      return;
    }
    if (div == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a division.')),
      );
      return;
    }

    final String classId = _classId(cls);
    final String divisionId = _divisionId(div);
    final String createdAt =
    DateFormat('yyyy-MM-dd').format(_selectedAttendanceDate);

    setState(() {
      _isSubmittingAttendance = true;
      _attendanceErrorMessage = null;
      _lastAttendanceQuerySummary =
      'class_id=$classId&division_id=$divisionId&created_at=$createdAt';
    });

    try {
      final SAdminAttendanceReportEntity report =
      await _superAdminServices.getAttendanceReport(
        classId: classId,
        divisionId: divisionId,
        createdAt: createdAt,
      );

      final List<dynamic> rows =
          (_safeRead(report, (d) => d.data) as List<dynamic>?) ?? const [];
      final bool? success = _safeRead<bool>(report, (d) => d.success);
      final String? message = _safeRead(report, (d) => d.message)?.toString();

      if (!mounted) return;
      setState(() {
        _attendanceRecords = List<dynamic>.from(rows);
        if (success == false && rows.isEmpty) {
          _attendanceErrorMessage =
          (message != null && message.trim().isNotEmpty)
              ? message.trim()
              : 'No attendance records returned.';
        }
      });
    } catch (e) {
      debugPrint('_submitAttendanceFilter error: $e');
      if (!mounted) return;
      setState(() {
        _attendanceErrorMessage = 'Failed to load attendance report.';
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmittingAttendance = false);
      }
    }
  }

  Future<void> _submitTeacherWorkingHoursFilter() async {
    if (_selectedTeacher == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a teacher.')),
      );
      return;
    }

    final String teacherId = _teacherId(_selectedTeacher).trim();
    if (teacherId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid teacher selection.')),
      );
      return;
    }

    setState(() {
      _isSubmittingWorkingHours = true;
      _workingHoursErrorMessage = null;
      _lastWorkingHoursQuerySummary =
      'teacher_id=$teacherId&year=$_selectedYear&month=$_selectedMonth';
    });

    try {
      final WorkingHourReportEntity report =
      await _superAdminServices.getTeacherWorkingHours(
        teacherId: teacherId,
        year: _selectedYear,
        month: _selectedMonth,
      );

      final List<dynamic> rows =
          (_safeRead(report, (d) => d.data) as List<dynamic>?) ?? const [];
      final bool? success = _safeRead<bool>(report, (d) => d.success);
      final String? message = _safeRead(report, (d) => d.message)?.toString();

      if (!mounted) return;
      setState(() {
        _workingHourRecords = List<dynamic>.from(rows);
        if (success == false && rows.isEmpty) {
          _workingHoursErrorMessage =
          (message != null && message.trim().isNotEmpty)
              ? message.trim()
              : 'No working hour records returned.';
        }
      });
    } catch (e) {
      debugPrint('_submitTeacherWorkingHoursFilter error: $e');
      if (!mounted) return;
      setState(() {
        _workingHoursErrorMessage = 'Failed to load teacher working hours.';
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmittingWorkingHours = false);
      }
    }
  }

  String _attendanceKpiValue() {
    if (_attendanceRecords.isEmpty) return '--%';
    int presentCount = 0;
    for (final row in _attendanceRecords) {
      if (_recordAttendanceStatus(row) == AttendanceStatus.present) {
        presentCount++;
      }
    }
    final double pct = (presentCount / _attendanceRecords.length) * 100;
    return '${pct.toStringAsFixed(1)}%';
  }

  String _teacherHoursKpiValue() {
    if (_workingHourRecords.isEmpty) return '--h';
    double totalHours = 0.0;
    for (final row in _workingHourRecords) {
      totalHours += _workingHourDurationHours(row);
    }
    final String formatted = totalHours == totalHours.roundToDouble()
        ? totalHours.toStringAsFixed(0)
        : totalHours.toStringAsFixed(1);
    return '${formatted}h';
  }

  String _adminsKpiValue() {
    if (!_hasLoadedAdmins && _adminList.isEmpty) return '--';
    return _adminList.length.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Super Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Reset filters',
            onPressed: () {
              final DateTime now = DateTime.now();
              setState(() {
                _selectedAttendanceDate =
                    DateTime(now.year, now.month, now.day);
                _selectedYear = _yearOptions.contains(now.year)
                    ? now.year
                    : _yearOptions.first;
                _selectedMonth = now.month;
                _searchQuery = '';
                _adminStatusFilter = 'All';
                _feeStatusFilter = 'All';
                _lastAttendanceQuerySummary = null;
                _attendanceErrorMessage = null;
                _attendanceRecords = [];
                _lastWorkingHoursQuerySummary = null;
                _workingHoursErrorMessage = null;
                _workingHourRecords = [];
              });
            },
            icon: const Icon(Icons.filter_alt_off),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildFilterBar(),
          const SizedBox(height: 14),
          _buildKpiGrid(),
          const SizedBox(height: 14),
          _buildSectionSelector(),
          const SizedBox(height: 14),
          _buildActiveSectionCard(),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedYear,
                    decoration: const InputDecoration(
                      labelText: 'Year',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: _yearOptions
                        .map(
                          (yr) => DropdownMenuItem<int>(
                        value: yr,
                        child: Text(yr.toString()),
                      ),
                    )
                        .toList(),
                    onChanged: (value) {
                      if (value == null || value == _selectedYear) return;
                      setState(() => _selectedYear = value);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedMonth,
                    decoration: const InputDecoration(
                      labelText: 'Month',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: List.generate(12, (i) {
                      final int m = i + 1;
                      return DropdownMenuItem<int>(
                        value: m,
                        child: Text(
                          DateFormat.MMMM().format(DateTime(2000, m, 1)),
                        ),
                      );
                    }),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _selectedMonth = value);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search student, teacher, admin, or invoice...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.65,
      children: [
        _kpiCard(
          'Attendance',
          _attendanceKpiValue(),
          Icons.fact_check,
          Colors.green,
        ),
        _kpiCard(
          'Teacher Hours',
          _teacherHoursKpiValue(),
          Icons.work_history,
          Colors.orange,
        ),
        _kpiCard(
          'Admins',
          _adminsKpiValue(),
          Icons.admin_panel_settings,
          Colors.blue,
        ),
        _kpiCard('Fees Collected', '₹--', Icons.payments, Colors.teal),
      ],
    );
  }

  Widget _kpiCard(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Icon(icon, size: 18, color: color),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionSelector() {
    final List<(SuperAdminSection, String, IconData)> tabs = [
      (
      SuperAdminSection.attendanceReport,
      'Attendance Report',
      Icons.event_available,
      ),
      (
      SuperAdminSection.teacherWorkingReport,
      "Teacher's working report",
      Icons.schedule,
      ),
      (SuperAdminSection.adminList, 'Admin List', Icons.people),
      (
      SuperAdminSection.feePaymentReport,
      'Fee Payment Report',
      Icons.receipt_long,
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: tabs.map((tab) {
          final bool selected = _activeSection == tab.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              avatar: Icon(tab.$3, size: 16),
              label: Text(tab.$2),
              selected: selected,
              onSelected: (_) {
                setState(() => _activeSection = tab.$1);
                if (tab.$1 == SuperAdminSection.attendanceReport &&
                    _classList.isEmpty &&
                    !_isLoadingClasses) {
                  _fetchClassesAndDivisions();
                } else if (tab.$1 == SuperAdminSection.teacherWorkingReport &&
                    _teacherList.isEmpty &&
                    !_isLoadingTeachers) {
                  _fetchTeachers();
                } else if (tab.$1 == SuperAdminSection.adminList &&
                    !_hasLoadedAdmins &&
                    !_isLoadingAdmins) {
                  _fetchAdmins();
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActiveSectionCard() {
    switch (_activeSection) {
      case SuperAdminSection.attendanceReport:
        return _buildAttendanceReportCard();
      case SuperAdminSection.teacherWorkingReport:
        return _buildTeacherWorkingReportCard();
      case SuperAdminSection.adminList:
        return _buildAdminListCard();
      case SuperAdminSection.feePaymentReport:
        return _buildFeePaymentReportCard();
    }
  }

  Widget _buildTeacherWorkingReportCard() {
    final String q = _searchQuery.trim().toLowerCase();

    final List<dynamic> filteredTeachers = q.isEmpty
        ? _teacherList
        : _teacherList.where((t) {
      final String name = _teacherName(t).toLowerCase();
      final String meta = _teacherSubtitle(t).toLowerCase();
      return name.contains(q) || meta.contains(q);
    }).toList();

    final List<dynamic> filteredRows = q.isEmpty
        ? _workingHourRecords
        : _workingHourRecords.where((row) {
      final String desc = _workingHourDescription(row).toLowerCase();
      final String meta = _workingHourMeta(row).toLowerCase();
      final String remarks = _workingHourRemarks(row).toLowerCase();
      return desc.contains(q) || meta.contains(q) || remarks.contains(q);
    }).toList();

    double totalHours = 0.0;
    for (final row in filteredRows) {
      totalHours += _workingHourDurationHours(row);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Teacher's Working Report",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  tooltip: 'Reload teachers',
                  onPressed: _isLoadingTeachers ? null : _fetchTeachers,
                  icon: const Icon(Icons.refresh, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<dynamic>(
              value: _teacherList.contains(_selectedTeacher)
                  ? _selectedTeacher
                  : null,
              decoration: InputDecoration(
                labelText: 'Teacher',
                prefixIcon: const Icon(Icons.person_outline),
                border: const OutlineInputBorder(),
                isDense: true,
                suffixIcon: _isLoadingTeachers
                    ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
                    : null,
              ),
              hint: const Text('Select Teacher'),
              items: _teacherList
                  .map(
                    (teacher) => DropdownMenuItem<dynamic>(
                  value: teacher,
                  child: Text(_teacherName(teacher)),
                ),
              )
                  .toList(),
              onChanged: _isLoadingTeachers || _teacherList.isEmpty
                  ? null
                  : (dynamic value) {
                setState(() => _selectedTeacher = value);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedYear,
                    decoration: const InputDecoration(
                      labelText: 'Year',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: _yearOptions
                        .map(
                          (yr) => DropdownMenuItem<int>(
                        value: yr,
                        child: Text(yr.toString()),
                      ),
                    )
                        .toList(),
                    onChanged: (value) {
                      if (value == null || value == _selectedYear) return;
                      setState(() => _selectedYear = value);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedMonth,
                    decoration: const InputDecoration(
                      labelText: 'Month',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: List.generate(12, (i) {
                      final int m = i + 1;
                      return DropdownMenuItem<int>(
                        value: m,
                        child: Text(
                          DateFormat.MMMM().format(DateTime(2000, m, 1)),
                        ),
                      );
                    }),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _selectedMonth = value);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: (_isLoadingTeachers || _isSubmittingWorkingHours)
                    ? null
                    : _submitTeacherWorkingHoursFilter,
                icon: _isSubmittingWorkingHours
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.search),
                label: Text(
                  _isSubmittingWorkingHours ? 'Submitting...' : 'Submit',
                ),
              ),
            ),
            if (_lastWorkingHoursQuerySummary != null) ...[
              const SizedBox(height: 8),
              Text(
                'Query: $_lastWorkingHoursQuerySummary',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
            if (filteredRows.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Chip(label: Text('Sessions: ${filteredRows.length}')),
                  Chip(
                    label: Text(
                      'Total Hours: ${totalHours.toStringAsFixed(1)}h',
                    ),
                    backgroundColor: Colors.orange.withValues(alpha: 0.14),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            if (_isSubmittingWorkingHours || _isLoadingTeachers)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_workingHoursErrorMessage != null && filteredRows.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    _workingHoursErrorMessage!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              )
            else if (_teachersErrorMessage != null && filteredTeachers.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      _teachersErrorMessage!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                )
              else if (filteredRows.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        _lastWorkingHoursQuerySummary != null
                            ? 'No working hour records found for ${DateFormat.MMMM().format(DateTime(_selectedYear, _selectedMonth, 1))} $_selectedYear.'
                            : _selectedTeacher != null
                            ? 'Select Year and Month, then tap Submit for ${_teacherName(_selectedTeacher)}.'
                            : 'Select a teacher, year, and month, then tap Submit.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                      ),
                    ),
                  )
                else
                  ...filteredRows.map((row) {
                    final double hours = _workingHourDurationHours(row);
                    final String remarks = _workingHourRemarks(row);
                    final String meta = _workingHourMeta(row);

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: Colors.orange.withValues(alpha: 0.14),
                        child: const Icon(
                          Icons.schedule,
                          color: Colors.orange,
                          size: 18,
                        ),
                      ),
                      title: Text(_workingHourDescription(row)),
                      subtitle: Text(
                        [
                          if (meta.isNotEmpty) meta,
                          if (remarks.isNotEmpty) 'Remarks: $remarks',
                        ].join('\n'),
                      ),
                      isThreeLine: meta.isNotEmpty && remarks.isNotEmpty,
                      trailing: Chip(
                        label: Text('${hours.toStringAsFixed(1)}h'),
                      ),
                    );
                  }),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceReportCard() {
    final String formattedDate =
    DateFormat('dd MMM yyyy').format(_selectedAttendanceDate);

    int presentCount = 0;
    int absentCount = 0;
    int lateCount = 0;
    for (final row in _attendanceRecords) {
      switch (_recordAttendanceStatus(row)) {
        case AttendanceStatus.present:
          presentCount++;
          break;
        case AttendanceStatus.absent:
          absentCount++;
          break;
        case AttendanceStatus.late:
          lateCount++;
          break;
        case AttendanceStatus.unknown:
          break;
      }
    }

    final String q = _searchQuery.trim().toLowerCase();
    final List<dynamic> filteredRecords = q.isEmpty
        ? _attendanceRecords
        : _attendanceRecords.where((row) {
      final String name = _recordStudentName(row).toLowerCase();
      final String status =
      _attendanceStatusLabel(_recordAttendanceStatus(row))
          .toLowerCase();
      return name.contains(q) || status.contains(q);
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Attendance Report',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  tooltip: 'Reload classes & divisions',
                  onPressed:
                  _isLoadingClasses ? null : _fetchClassesAndDivisions,
                  icon: const Icon(Icons.refresh, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: _pickAttendanceDate,
              borderRadius: BorderRadius.circular(4),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date',
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(formattedDate),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ClassListData>(
              value: _selectedClass,
              decoration: InputDecoration(
                labelText: 'Class',
                prefixIcon: const Icon(Icons.class_outlined),
                border: const OutlineInputBorder(),
                isDense: true,
                suffixIcon: _isLoadingClasses
                    ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
                    : null,
              ),
              hint: const Text('Select Class'),
              items: _classList
                  .map(
                    (cls) => DropdownMenuItem<ClassListData>(
                  value: cls,
                  child: Text(_className(cls)),
                ),
              )
                  .toList(),
              onChanged: _isLoadingClasses
                  ? null
                  : (ClassListData? value) {
                if (value == null || value == _selectedClass) return;
                setState(() => _selectedClass = value);
                _fetchDivisionsByClass(_classId(value));
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<DivisionListData>(
              value: _selectedDivision,
              decoration: InputDecoration(
                labelText: 'Division',
                prefixIcon: const Icon(Icons.account_tree_outlined),
                border: const OutlineInputBorder(),
                isDense: true,
                suffixIcon: _isLoadingDivisions
                    ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
                    : null,
              ),
              hint: const Text('Select Division'),
              items: _divisionList
                  .map(
                    (div) => DropdownMenuItem<DivisionListData>(
                  value: div,
                  child: Text(_divisionName(div)),
                ),
              )
                  .toList(),
              onChanged: _isLoadingDivisions || _divisionList.isEmpty
                  ? null
                  : (DivisionListData? value) {
                setState(() => _selectedDivision = value);
              },
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: (_isLoadingClasses ||
                    _isLoadingDivisions ||
                    _isSubmittingAttendance)
                    ? null
                    : _submitAttendanceFilter,
                icon: _isSubmittingAttendance
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.search),
                label: Text(
                  _isSubmittingAttendance ? 'Submitting...' : 'Submit',
                ),
              ),
            ),
            if (_attendanceRecords.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Chip(
                    label: Text('Present: $presentCount'),
                    backgroundColor: Colors.green.withValues(alpha: 0.14),
                  ),
                  Chip(
                    label: Text('Absent: $absentCount'),
                    backgroundColor: Colors.red.withValues(alpha: 0.14),
                  ),
                  Chip(
                    label: Text('Late: $lateCount'),
                    backgroundColor: Colors.orange.withValues(alpha: 0.14),
                  ),
                ],
              ),
            ],
            if (_lastAttendanceQuerySummary != null) ...[
              const SizedBox(height: 8),
              Text(
                'Query: $_lastAttendanceQuerySummary',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
            const SizedBox(height: 12),
            if (_isSubmittingAttendance)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_attendanceErrorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    _attendanceErrorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              )
            else if (filteredRecords.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      children: [
                        Icon(
                          Icons.event_available,
                          size: 36,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _lastAttendanceQuerySummary != null
                              ? 'No attendance records found for $formattedDate.'
                              : 'Select date, class, and division, then tap Submit.',
                          textAlign: TextAlign.center,
                          style:
                          const TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...filteredRecords.map((row) {
                  final AttendanceStatus status = _recordAttendanceStatus(row);
                  final String statusLabel = _attendanceStatusLabel(status);
                  final String meta = _recordClassDivisionMeta(row);

                  Color badgeColor = Colors.grey;
                  IconData badgeIcon = Icons.help_outline;
                  if (status == AttendanceStatus.present) {
                    badgeColor = Colors.green;
                    badgeIcon = Icons.check;
                  } else if (status == AttendanceStatus.absent) {
                    badgeColor = Colors.red;
                    badgeIcon = Icons.close;
                  } else if (status == AttendanceStatus.late) {
                    badgeColor = Colors.orange;
                    badgeIcon = Icons.schedule;
                  }

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: badgeColor.withValues(alpha: 0.14),
                      child: Icon(badgeIcon, color: badgeColor, size: 18),
                    ),
                    title: Text(_recordStudentName(row)),
                    subtitle: meta.isNotEmpty ? Text(meta) : null,
                    trailing: Chip(
                      backgroundColor: badgeColor.withValues(alpha: 0.14),
                      label: Text(statusLabel),
                    ),
                  );
                }),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminListCard() {
    final String q = _searchQuery.trim().toLowerCase();
    final List<dynamic> filteredAdmins = _adminList.where((admin) {
      final bool isActive = _isAdminActive(admin);
      if (_adminStatusFilter == 'Active' && !isActive) return false;
      if (_adminStatusFilter == 'Inactive' && isActive) return false;

      if (q.isEmpty) return true;
      final String name = _adminName(admin).toLowerCase();
      final String meta = _adminSubtitle(admin).toLowerCase();
      return name.contains(q) || meta.contains(q);
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Admin List',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    DropdownButton<String>(
                      value: _adminStatusFilter,
                      items: const ['All', 'Active', 'Inactive']
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                      )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _adminStatusFilter = v);
                      },
                    ),
                    IconButton(
                      tooltip: 'Reload admins',
                      onPressed: _isLoadingAdmins ? null : _fetchAdmins,
                      icon: const Icon(Icons.refresh, size: 20),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isLoadingAdmins)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_adminsErrorMessage != null && _adminList.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    _adminsErrorMessage!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              )
            else if (filteredAdmins.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 36,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'No matching admin accounts.',
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...filteredAdmins.map((admin) {
                  final bool isActive = _isAdminActive(admin);
                  final String subtitle = _adminSubtitle(admin);
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.withValues(alpha: 0.14),
                      child: const Icon(
                        Icons.admin_panel_settings,
                        color: Colors.blue,
                        size: 18,
                      ),
                    ),
                    title: Text(_adminName(admin)),
                    subtitle: subtitle.isNotEmpty
                        ? Text(subtitle)
                        : Text('ID #${_adminId(admin)}'),
                    trailing: Chip(
                      backgroundColor: (isActive ? Colors.green : Colors.grey)
                          .withValues(alpha: 0.14),
                      label: Text(isActive ? 'Active' : 'Inactive'),
                    ),
                  );
                }),
          ],
        ),
      ),
    );
  }

  Widget _buildFeePaymentReportCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Fee Payment Report',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                DropdownButton<String>(
                  value: _feeStatusFilter,
                  items: const ['All', 'Paid', 'Partial', 'Pending']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _feeStatusFilter = v);
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 36,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Fee payment records will appear here.',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}