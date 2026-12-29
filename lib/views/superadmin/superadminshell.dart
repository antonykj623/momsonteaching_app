import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/model_datas/fee_collection_entity.dart';
import '../../data/services/superadminservices.dart';
import '../../data/super_admin_model/admin_create_response_entity.dart';
import '../../data/super_admin_model/class_list_entity.dart';
import '../../data/super_admin_model/dashboard_data_entity.dart';
import '../../data/super_admin_model/division_list_entity.dart';
import '../../data/super_admin_model/s_admin_attendance_report_entity.dart';
import '../../data/super_admin_model/teachers_list_entity.dart';
import '../../data/super_admin_model/working_hour_report_entity.dart';
import '../auth/login_screen.dart';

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
  String _feeStatusFilter = 'All'; // All, Paid, Pending

  // Dashboard summary KPI state (from getAdminDashboard)
  DashboardDataEntity? _dashboardData;
  bool _isLoadingDashboard = false;
  String? _dashboardErrorMessage;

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
  String? _deletingAdminId;

  // Fee payment report state
  List<dynamic> _feeRecords = [];
  bool _isLoadingFees = false;
  bool _hasLoadedFees = false;
  String? _feesErrorMessage;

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
        _fetchDashboardSummary();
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

  double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString().trim());
  }

  DateTime? _parseIsoDate(dynamic value) {
    final String raw = (value ?? '').toString().trim();
    if (raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }

  Future<void> _fetchDashboardSummary() async {
    setState(() {
      _isLoadingDashboard = true;
      _dashboardErrorMessage = null;
    });

    try {
      final DashboardDataEntity entity =
      await _superAdminServices.getAdminDashboard(
        _selectedYear.toString(),
        _selectedMonth.toString(),
      );

      if (!mounted) return;
      final bool isSuccess =
          _safeRead<bool>(entity, (d) => d.success) ?? true;
      final dynamic payload = _safeRead(entity, (d) => d.data);

      setState(() {
        _dashboardData = entity;
        _isLoadingDashboard = false;
        if (!isSuccess && payload == null) {
          _dashboardErrorMessage =
              (_safeRead(entity, (d) => d.message) ?? 'Failed to load KPIs.')
                  .toString();
        }
      });
    } catch (e) {
      debugPrint('_fetchDashboardSummary error: $e');
      if (!mounted) return;
      setState(() {
        _isLoadingDashboard = false;
        _dashboardErrorMessage = 'Failed to load dashboard summary.';
      });
    }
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

  // Fee collection readers
  bool _isFeePaid(dynamic row) {
    final dynamic raw = row is Map
        ? (row['paid_status'] ?? row['is_paid'] ?? row['status'] ?? 0)
        : (_safeRead(row, (d) => d.paidStatus) ??
        _safeRead(row, (d) => d.isPaid) ??
        0);
    if (raw is bool) return raw;
    if (raw is num) return raw != 0;
    final String normalized = raw.toString().trim().toLowerCase();
    return normalized == '1' || normalized == 'paid' || normalized == 'true';
  }

  double _feeAmount(dynamic row) {
    final dynamic raw = row is Map
        ? (row['amount'] ?? row['fee_amount'] ?? row['total_amount'] ?? 0)
        : (_safeRead(row, (d) => d.amount) ??
        _safeRead(row, (d) => d.feeAmount) ??
        0);
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw.toString().trim()) ?? 0.0;
  }

  String _feeTitle(dynamic row) {
    if (row is Map) {
      final dynamic student = row['student'];
      final String studentName =
      student is Map ? (student['name'] ?? '').toString().trim() : '';
      final String label =
      (row['fee_type'] ?? row['title'] ?? row['invoice_no'] ?? '')
          .toString()
          .trim();
      if (studentName.isNotEmpty && label.isNotEmpty) {
        return '$studentName • $label';
      }
      if (studentName.isNotEmpty) return studentName;
      if (label.isNotEmpty) return label;
      return 'Fee #${row['id'] ?? ''}';
    }

    final dynamic student = _safeRead(row, (d) => d.student);
    final String studentName =
    (_safeRead(student, (d) => d.name) ?? '').toString().trim();
    final String title = (_safeRead(row, (d) => d.title) ??
        _safeRead(row, (d) => d.feeType) ??
        '')
        .toString()
        .trim();
    if (studentName.isNotEmpty && title.isNotEmpty) {
      return '$studentName • $title';
    }
    return studentName.isNotEmpty
        ? studentName
        : (title.isNotEmpty ? title : 'Fee Record');
  }

  String _feeSubtitle(dynamic row) {
    final String dateRaw = (row is Map
        ? (row['paid_at'] ?? row['due_date'] ?? row['created_at'] ?? '')
        : (_safeRead(row, (d) => d.paidAt) ??
        _safeRead(row, (d) => d.dueDate) ??
        _safeRead(row, (d) => d.createdAt) ??
        ''))
        .toString()
        .trim();
    final String formattedDate = dateRaw.isEmpty
        ? ''
        : (DateTime.tryParse(dateRaw) != null
        ? DateFormat('dd MMM yyyy').format(DateTime.parse(dateRaw).toLocal())
        : dateRaw);

    final String invoice = (row is Map
        ? (row['invoice_no'] ?? row['receipt_no'] ?? '')
        : (_safeRead(row, (d) => d.invoiceNo) ?? ''))
        .toString()
        .trim();

    return [
      if (invoice.isNotEmpty) 'Inv #$invoice',
      if (formattedDate.isNotEmpty) formattedDate,
    ].join(' • ');
  }

  String? _paidStatusParamForFilter(String filter) {
    switch (filter) {
      case 'Paid':
        return '1';
      case 'Pending':
        return '0';
      default:
        return null;
    }
  }

  Future<void> _fetchFeeCollection({String? statusFilter}) async {
    final String filter = statusFilter ?? _feeStatusFilter;

    setState(() {
      _isLoadingFees = true;
      _feesErrorMessage = null;
    });

    try {
      final String? paidStatusParam = _paidStatusParamForFilter(filter);
      final List<dynamic> combinedRows = [];

      if (paidStatusParam != null) {
        final FeeCollectionEntity entity =
        await _superAdminServices.getFeeCollectionbyStatus(paidStatusParam);
        final List<dynamic> rows =
            (_safeRead(entity, (d) => d.data) as List<dynamic>?) ?? const [];
        combinedRows.addAll(rows);
      } else {
        final List<FeeCollectionEntity> results = await Future.wait([
          _superAdminServices.getFeeCollectionbyStatus('1'),
          _superAdminServices.getFeeCollectionbyStatus('0'),
        ]);
        for (final entity in results) {
          final List<dynamic> rows =
              (_safeRead(entity, (d) => d.data) as List<dynamic>?) ?? const [];
          combinedRows.addAll(rows);
        }
      }

      if (!mounted) return;
      setState(() {
        _feeRecords = combinedRows;
        _hasLoadedFees = true;
        _isLoadingFees = false;
        if (combinedRows.isEmpty) {
          _feesErrorMessage = 'No fee records found for $filter.';
        }
      });
    } catch (e) {
      debugPrint('_fetchFeeCollection error: $e');
      if (!mounted) return;
      setState(() {
        _hasLoadedFees = true;
        _isLoadingFees = false;
        _feesErrorMessage = 'Failed to load fee payment report.';
      });
    }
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

  Future<bool> _showDeleteConfirmationDialog({
    required String title,
    required String message,
    String confirmLabel = 'Delete',
    String cancelLabel = 'Cancel',
  }) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.warning_amber_rounded,
            color: Colors.redAccent,
            size: 32,
          ),
          title: Text(title),
          content: Text(
            message,
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.spaceBetween,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(cancelLabel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    );

    return confirmed == true;
  }

  Future<void> _confirmAndDeleteAdmin(dynamic admin) async {
    final String adminId = _adminId(admin).trim();
    final String adminName = _adminName(admin);

    if (adminId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid admin ID.')),
      );
      return;
    }

    final bool confirmed = await _showDeleteConfirmationDialog(
      title: 'Delete Admin?',
      message:
      'This will permanently remove $adminName (ID #$adminId) from the admin list.',
    );

    if (!confirmed || !mounted) return;

    setState(() => _deletingAdminId = adminId);

    try {
      final AdminCreateResponseEntity result =
      await _superAdminServices.deleteAdminuser(id: adminId);

      if (!mounted) return;

      final bool isSuccess =
          _safeRead<bool>(result, (d) => d.success) ?? false;
      final String message =
      (_safeRead(result, (d) => d.message) ?? '').toString().trim();

      if (isSuccess) {
        setState(() {
          _adminList.removeWhere((item) => _adminId(item).trim() == adminId);
          if (_adminList.isEmpty) {
            _adminsErrorMessage = 'No admin accounts found.';
          }
        });
        _fetchDashboardSummary();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message.isNotEmpty ? message : 'Deleted $adminName.',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message.isNotEmpty ? message : 'Failed to delete $adminName.',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('deleteAdminuser UI error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error deleting admin.')),
      );
    } finally {
      if (mounted) {
        setState(() => _deletingAdminId = null);
      }
    }
  }

  Future<void> _showAddAdminDialog() async {
    final _AddAdminDraft? draftAdmin = await showDialog<_AddAdminDraft>(
      context: context,
      builder: (_) => const _AddAdminDialog(),
    );

    if (draftAdmin == null || !mounted) return;

    final bool? isOtpVerified = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _OtpVerificationDialog(
        email: draftAdmin.email,
        mobile: draftAdmin.mobile,
      ),
    );

    if (isOtpVerified != true || !mounted) return;

    setState(() {
      _isLoadingAdmins = true;
      _adminsErrorMessage = null;
    });

    try {
      final AdminCreateResponseEntity result =
      await _superAdminServices.addAdminuser(
        name: draftAdmin.name,
        email: draftAdmin.email,
        mobile: draftAdmin.mobile,
      );

      if (!mounted) return;

      final bool isSuccess =
          _safeRead<bool>(result, (d) => d.success) ?? false;
      final String message =
      (_safeRead(result, (d) => d.message) ?? '').toString().trim();

      if (isSuccess) {
        await Future.wait([_fetchAdmins(), _fetchDashboardSummary()]);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message.isNotEmpty ? message : 'Admin created successfully.',
            ),
          ),
        );
      } else {
        setState(() => _isLoadingAdmins = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message.isNotEmpty ? message : 'Failed to create admin.May be this email has already taken',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('addAdminuser UI error: $e');
      if (!mounted) return;
      setState(() => _isLoadingAdmins = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error creating admin.')),
      );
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

  dynamic get _dashboardPayload => _safeRead(_dashboardData, (d) => d.data);

  String _attendanceKpiValue() {
    final double? apiPct = _toDouble(
      _safeRead(_dashboardPayload, (d) => d.attendancePercentage) ??
          ( _dashboardPayload is Map
              ? _dashboardPayload['attendance_percentage']
              : null ),
    );
    if (apiPct != null) {
      return '${apiPct.toStringAsFixed(1)}%';
    }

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
    final double? apiHours = _toDouble(
      _safeRead(_dashboardPayload, (d) => d.teachingHoursSum) ??
          ( _dashboardPayload is Map
              ? _dashboardPayload['teaching_hours_sum']
              : null ),
    );
    if (apiHours != null) {
      final String formatted = apiHours == apiHours.roundToDouble()
          ? apiHours.toStringAsFixed(0)
          : apiHours.toStringAsFixed(1);
      return '${formatted}h';
    }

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
    final dynamic rawCount = _safeRead(_dashboardPayload, (d) => d.adminsCount) ??
        ( _dashboardPayload is Map ? _dashboardPayload['admins_count'] : null );
    if (rawCount != null) {
      return _toIntFlag(rawCount).toString();
    }

    if (!_hasLoadedAdmins && _adminList.isEmpty) return '--';
    return _adminList.length.toString();
  }

  String _feesCollectedKpiValue() {
    final dynamic feesObj = _safeRead(_dashboardPayload, (d) => d.fees) ??
        ( _dashboardPayload is Map ? _dashboardPayload['fees'] : null );
    final double? apiCollected = _toDouble(
      _safeRead(feesObj, (d) => d.collectedAmount) ??
          ( feesObj is Map ? feesObj['collected_amount'] : null ),
    );
    if (apiCollected != null) {
      return '₹${apiCollected.toStringAsFixed(0)}';
    }

    if (!_hasLoadedFees && _feeRecords.isEmpty) return '₹--';
    double total = 0.0;
    for (final row in _feeRecords) {
      if (_isFeePaid(row)) {
        total += _feeAmount(row);
      }
    }
    return '₹${total.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text('Super Admin Dashboard',style: TextStyle(fontSize: 15),),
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
                _feeStatusFilter = 'All';
                _lastAttendanceQuerySummary = null;
                _attendanceErrorMessage = null;
                _attendanceRecords = [];
                _lastWorkingHoursQuerySummary = null;
                _workingHoursErrorMessage = null;
                _workingHourRecords = [];
              });
              _fetchDashboardSummary();
            },
            icon: const Icon(Icons.filter_alt_off),
          ),

          IconButton(
            onPressed: () async {
              final bool? confirmed = await showDialog<bool>(
                context: context,
                builder: (BuildContext dialogContext) {
                  return AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                        ),
                        child: const Text('Logout'),
                      ),
                    ],
                  );
                },
              );

              if (confirmed != true) return;

              final SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.clear();

              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) =>  LoginScreen()), // replace with your login widget
                    (route) => false,
              );
            },
            icon: const Icon(Icons.logout, color: Colors.white),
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
        child: Row(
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
                  _fetchDashboardSummary();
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
                  if (value == null || value == _selectedMonth) return;
                  setState(() => _selectedMonth = value);
                  _fetchDashboardSummary();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiGrid() {
    return Column(
      children: [
        if (_dashboardErrorMessage != null && _dashboardData == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _dashboardErrorMessage!,
              style: const TextStyle(fontSize: 12, color: Colors.redAccent),
            ),
          ),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.65,
          children: [
            _kpiCard(
              'Attendance',
              _isLoadingDashboard ? '...' : _attendanceKpiValue(),
              Icons.fact_check,
              Colors.green,
            ),
            _kpiCard(
              'Teacher Hours',
              _isLoadingDashboard ? '...' : _teacherHoursKpiValue(),
              Icons.work_history,
              Colors.orange,
            ),
            _kpiCard(
              'Admins',
              _isLoadingDashboard ? '...' : _adminsKpiValue(),
              Icons.admin_panel_settings,
              Colors.blue,
            ),
            _kpiCard(
              'Fees Collected',
              _isLoadingDashboard ? '...' : _feesCollectedKpiValue(),
              Icons.payments,
              Colors.teal,
            ),
          ],
        ),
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
                } else if (tab.$1 == SuperAdminSection.feePaymentReport &&
                    !_hasLoadedFees &&
                    !_isLoadingFees) {
                  _fetchFeeCollection();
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
                      _fetchDashboardSummary();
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
                      if (value == null || value == _selectedMonth) return;
                      setState(() => _selectedMonth = value);
                      _fetchDashboardSummary();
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
                    FilledButton.tonalIcon(
                      onPressed: _isLoadingAdmins ? null : _showAddAdminDialog,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add'),
                    ),
                    const SizedBox(width: 4),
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
                  final String adminId = _adminId(admin).trim();
                  final bool isDeleting = _deletingAdminId == adminId;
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
                        : Text('ID #$adminId'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Chip(
                          backgroundColor: (isActive ? Colors.green : Colors.grey)
                              .withValues(alpha: 0.14),
                          label: Text(isActive ? 'Active' : 'Inactive'),
                        ),
                        IconButton(
                          tooltip: 'Delete admin',
                          onPressed: isDeleting
                              ? null
                              : () => _confirmAndDeleteAdmin(admin),
                          icon: isDeleting
                              ? const SizedBox(
                            width: 18,
                            height: 18,
                            child:
                            CircularProgressIndicator(strokeWidth: 2),
                          )
                              : const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
          ],
        ),
      ),
    );
  }

  Widget _buildFeePaymentReportCard() {
    final String q = _searchQuery.trim().toLowerCase();
    final List<dynamic> filteredFees = _feeRecords.where((row) {
      if (q.isEmpty) return true;
      final String title = _feeTitle(row).toLowerCase();
      final String sub = _feeSubtitle(row).toLowerCase();
      return title.contains(q) || sub.contains(q);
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
                  'Payment Report',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    DropdownButton<String>(
                      value: _feeStatusFilter,
                      items: const ['All', 'Paid', 'Pending']
                          .map(
                            (s) => DropdownMenuItem(
                          value: s,
                          child: Text(
                            s,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      )
                          .toList(),
                      onChanged: _isLoadingFees
                          ? null
                          : (v) {
                        if (v == null || v == _feeStatusFilter) return;
                        setState(() => _feeStatusFilter = v);
                        _fetchFeeCollection(statusFilter: v);
                      },
                    ),
                    IconButton(
                      tooltip: 'Reload fees',
                      onPressed:
                      _isLoadingFees ? null : () => _fetchFeeCollection(),
                      icon: const Icon(Icons.refresh, size: 20),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isLoadingFees)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_feesErrorMessage != null && filteredFees.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    _feesErrorMessage!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              )
            else if (filteredFees.isEmpty)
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
                          'No matching fee payment records.',
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...filteredFees.map((row) {
                  final bool paid = _isFeePaid(row);
                  final double amount = _feeAmount(row);
                  final String subtitle = _feeSubtitle(row);
                  final Color statusColor = paid ? Colors.green : Colors.orange;

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: statusColor.withValues(alpha: 0.14),
                      child: Icon(
                        paid ? Icons.check_circle_outline : Icons.pending_outlined,
                        color: statusColor,
                        size: 18,
                      ),
                    ),
                    title: Text(_feeTitle(row)),
                    subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹${amount.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Chip(
                          visualDensity: VisualDensity.compact,
                          backgroundColor: statusColor.withValues(alpha: 0.14),
                          label: Text(paid ? 'Paid' : 'Pending'),
                        ),
                      ],
                    ),
                  );
                }),
          ],
        ),
      ),
    );
  }
}

class _AddAdminDraft {
  final String name;
  final String email;
  final String mobile;

  const _AddAdminDraft({
    required this.name,
    required this.email,
    required this.mobile,
  });
}

class _AddAdminDialog extends StatefulWidget {
  const _AddAdminDialog();

  @override
  State<_AddAdminDialog> createState() => _AddAdminDialogState();
}

class _AddAdminDialogState extends State<_AddAdminDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      _AddAdminDraft(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        mobile: _mobileController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Admin'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter admin name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter email';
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
                  isDense: true,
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
          child: const Text('Continue'),
        ),
      ],
    );
  }
}

class _OtpVerificationDialog extends StatefulWidget {
  final String email;
  final String mobile;

  const _OtpVerificationDialog({
    required this.email,
    required this.mobile,
  });

  @override
  State<_OtpVerificationDialog> createState() => _OtpVerificationDialogState();
}

class _OtpVerificationDialogState extends State<_OtpVerificationDialog> {
  // Replace with your SMTP settings (or move OTP sending to your Laravel backend)
  static const String _smtpHost = 'smtp.gmail.com';
  static const int _smtpPort = 587;
  static const String _smtpUsername = 'momsonteaching0.2@gmail.com';
  static const String _smtpPassword = 'rxad cbtb bkax tuiz';
  static const String _fromEmail = 'momsonteaching0.2@gmail.com';
  static const String _fromName = 'MOT Verification';
  static const int _resendCooldownSeconds = 60;
  static const Duration _otpExpiry = Duration(minutes: 5);

  final GlobalKey<FormState> _otpFormKey = GlobalKey<FormState>();
  final TextEditingController _otpController = TextEditingController();

  String? _sentOtp;
  DateTime? _otpExpiresAt;
  String? _otpError;
  bool _isSendingOtp = false;
  bool _isVerifying = false;
  int _resendRemaining = 0;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _sendOtp();
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  String _generateOtp({int length = 6}) {
    final Random rng = Random.secure();
    final StringBuffer sb = StringBuffer();
    for (int i = 0; i < length; i++) {
      sb.write(rng.nextInt(10));
    }
    return sb.toString();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendRemaining = _resendCooldownSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendRemaining <= 1) {
        timer.cancel();
        setState(() => _resendRemaining = 0);
      } else {
        setState(() => _resendRemaining--);
      }
    });
  }

  Future<void> _sendOtp() async {
    final String email = widget.email.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _otpError = 'Invalid admin email address for OTP.');
      return;
    }
    if (_isSendingOtp) return;

    final String otp = _generateOtp();
    setState(() {
      _isSendingOtp = true;
      _otpError = null;
    });

    final SmtpServer smtpServer = SmtpServer(
      _smtpHost,
      port: _smtpPort,
      username: _smtpUsername,
      password: _smtpPassword,
      ssl: _smtpPort == 465,
    );

    final Message message = Message()
      ..from = const Address(_fromEmail, _fromName)
      ..recipients.add(email)
      ..subject = 'MOT Super Admin Verification OTP'
      ..text = 'Your OTP is $otp. It expires in ${_otpExpiry.inMinutes} minutes.'
      ..html = '''
        <p>Your verification code to add a new admin is:</p>
        <h2 style="letter-spacing: 4px;">$otp</h2>
        <p>This code expires in ${_otpExpiry.inMinutes} minutes.</p>
      ''';

    try {
      await send(message, smtpServer);
      if (!mounted) return;
      _sentOtp = otp;
      _otpExpiresAt = DateTime.now().add(_otpExpiry);
      _startResendTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('OTP sent to $email.')),
      );
    } on MailerException catch (e) {
      debugPrint('Mailer OTP error: $e');
      if (!mounted) return;
      setState(() => _otpError = 'Failed to send OTP email. Check SMTP settings.');
    } catch (e) {
      debugPrint('OTP send error: $e');
      if (!mounted) return;
      setState(() => _otpError = 'Error sending OTP email.');
    } finally {
      if (mounted) {
        setState(() => _isSendingOtp = false);
      }
    }
  }

  Future<void> _verifyOtp() async {
    if (!(_otpFormKey.currentState?.validate() ?? false)) return;

    final String enteredOtp = _otpController.text.trim();
    setState(() {
      _isVerifying = true;
      _otpError = null;
    });

    try {
      if (_sentOtp == null || _otpExpiresAt == null) {
        setState(() {
          _isVerifying = false;
          _otpError = 'OTP was not sent yet. Tap Resend OTP.';
        });
        return;
      }

      if (DateTime.now().isAfter(_otpExpiresAt!)) {
        setState(() {
          _isVerifying = false;
          _otpError = 'OTP expired. Tap Resend OTP.';
        });
        return;
      }

      if (enteredOtp != _sentOtp) {
        setState(() {
          _isVerifying = false;
          _otpError = 'Invalid OTP. Please try again.';
        });
        return;
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      debugPrint('OTP verification error: $e');
      if (!mounted) return;
      setState(() {
        _isVerifying = false;
        _otpError = 'Failed to verify OTP. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool busy = _isVerifying || _isSendingOtp;

    return AlertDialog(
      title: const Text('Verify OTP'),
      content: Form(
        key: _otpFormKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.mobile.isNotEmpty
                  ? 'Enter the OTP sent to ${widget.email} / ${widget.mobile}.'
                  : 'Enter the OTP sent to ${widget.email}.',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              autofocus: true,
              enabled: !busy,
              decoration: InputDecoration(
                labelText: 'OTP',
                hintText: 'Enter 6-digit OTP',
                border: const OutlineInputBorder(),
                isDense: true,
                errorText: _otpError,
              ),
              validator: (value) {
                final String trimmed = (value ?? '').trim();
                if (trimmed.isEmpty) return 'OTP is required';
                if (!RegExp(r'^\d{4,6}$').hasMatch(trimmed)) {
                  return 'Enter a valid 4–6 digit OTP';
                }
                return null;
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: (busy || _resendRemaining > 0) ? null : _sendOtp,
                child: _isSendingOtp
                    ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : Text(
                  _resendRemaining > 0
                      ? 'Resend in ${_resendRemaining}s'
                      : 'Resend OTP',
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: busy ? null : _verifyOtp,
          child: _isVerifying
              ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Text('Verify & Create'),
        ),
      ],
    );
  }
}