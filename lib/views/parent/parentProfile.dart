import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/model_datas/studentdata_entity.dart';
import '../../data/services/StudentServices.dart';
import '../utilities/utils.dart';

class ChildAttendanceRecord {
  final DateTime date;
  final String status; // 'Present', 'Absent', 'Late'
  final String? note;

  const ChildAttendanceRecord({
    required this.date,
    required this.status,
    this.note,
  });
}

class ChildExamMarkRecord {
  final String examName;
  final String subject;
  final double marksObtained;
  final double maxMarks;
  final String teacherRemarks;

  const ChildExamMarkRecord({
    required this.examName,
    required this.subject,
    required this.marksObtained,
    required this.maxMarks,
    required this.teacherRemarks,
  });

  double get percentage => maxMarks > 0 ? (marksObtained / maxMarks) * 100 : 0;
}

class ChildAcademicDetails {
  final String rollNumber;
  final String bloodGroup;
  final int totalDays;
  final int presentDays;
  final int absentDays;
  final int lateDays;
  final List<ChildAttendanceRecord> recentAttendance;
  final List<ChildExamMarkRecord> examMarks;

  const ChildAcademicDetails({
    required this.rollNumber,
    required this.bloodGroup,
    required this.totalDays,
    required this.presentDays,
    required this.absentDays,
    required this.lateDays,
    required this.recentAttendance,
    required this.examMarks,
  });

  double get attendancePercentage =>
      totalDays > 0 ? (presentDays / totalDays) * 100 : 0;
}

class ParentProfileScreen extends StatefulWidget {
  const ParentProfileScreen({super.key});

  @override
  State<ParentProfileScreen> createState() => _ParentProfileScreenState();
}

class _ParentProfileScreenState extends State<ParentProfileScreen> {
  final List<StudentdataData> studentdata = [];
  StudentdataData? _selectedStudent;
  bool _isLoaderShowing = false;

  final Map<int, ChildAcademicDetails> _sampleDetailsById = {
    1: ChildAcademicDetails(
      rollNumber: 'STU-001',
      bloodGroup: 'B+',
      totalDays: 120,
      presentDays: 111,
      absentDays: 6,
      lateDays: 3,
      recentAttendance: [
        ChildAttendanceRecord(date: DateTime(2026, 12, 16), status: 'Present'),
        ChildAttendanceRecord(
          date: DateTime(2026, 12, 15),
          status: 'Late',
          note: 'Arrived 10 mins late',
        ),
        ChildAttendanceRecord(date: DateTime(2026, 12, 14), status: 'Present'),
        ChildAttendanceRecord(
          date: DateTime(2026, 12, 11),
          status: 'Absent',
          note: 'Medical leave',
        ),
      ],
      examMarks: const [
        ChildExamMarkRecord(
          examName: 'Mid-Term Assessment',
          subject: 'Mathematics',
          marksObtained: 44,
          maxMarks: 50,
          teacherRemarks:
          'Strong problem-solving skills; keep practicing word problems.',
        ),
        ChildExamMarkRecord(
          examName: 'Mid-Term Assessment',
          subject: 'Science',
          marksObtained: 41,
          maxMarks: 50,
          teacherRemarks:
          'Good understanding of core concepts; neat diagrams.',
        ),
        ChildExamMarkRecord(
          examName: 'Mid-Term Assessment',
          subject: 'English',
          marksObtained: 39,
          maxMarks: 50,
          teacherRemarks:
          'Clear comprehension; work on vocabulary and essay structure.',
        ),
      ],
    ),
    2: ChildAcademicDetails(
      rollNumber: 'STU-002',
      bloodGroup: 'O+',
      totalDays: 120,
      presentDays: 115,
      absentDays: 4,
      lateDays: 1,
      recentAttendance: [
        ChildAttendanceRecord(date: DateTime(2026, 12, 16), status: 'Present'),
        ChildAttendanceRecord(date: DateTime(2026, 12, 15), status: 'Present'),
        ChildAttendanceRecord(date: DateTime(2026, 12, 14), status: 'Present'),
        ChildAttendanceRecord(
          date: DateTime(2026, 12, 10),
          status: 'Absent',
          note: 'Family event',
        ),
      ],
      examMarks: const [
        ChildExamMarkRecord(
          examName: 'Mid-Term Assessment',
          subject: 'Mathematics',
          marksObtained: 47,
          maxMarks: 50,
          teacherRemarks:
          'Excellent accuracy with multiplication and division.',
        ),
        ChildExamMarkRecord(
          examName: 'Mid-Term Assessment',
          subject: 'English',
          marksObtained: 45,
          maxMarks: 50,
          teacherRemarks:
          'Confident reading and neat handwriting; keep it up!',
        ),
        ChildExamMarkRecord(
          examName: 'Mid-Term Assessment',
          subject: 'Environmental Studies',
          marksObtained: 43,
          maxMarks: 50,
          teacherRemarks:
          'Active participation in class discussions and activities.',
        ),
      ],
    ),
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        getParentChildren();
      }
    });
  }

  void _showLoader() {
    if (!mounted || _isLoaderShowing) return;
    _isLoaderShowing = true;
    Utils().showLoaderDialog(context);
  }

  void _hideLoader() {
    if (!_isLoaderShowing) return;
    _isLoaderShowing = false;
    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  Future<void> getParentChildren() async {
    _showLoader();

    try {
      final StudentdataEntity studentdataEntity =
      await StudentService().getChildrenData();
      _hideLoader();

      if (!mounted) return;

      final List<StudentdataData> fetchedStudents =
          studentdataEntity.data ?? [];

      if (studentdataEntity.success && fetchedStudents.isNotEmpty) {
        setState(() {
          studentdata
            ..clear()
            ..addAll(fetchedStudents);
          _selectedStudent = studentdata.first;
        });
      }
    } catch (e) {
      debugPrint('getParentChildren error: $e');
      _hideLoader();
    }
  }

  StudentdataDataParentUser? _resolveParentUser() {
    if (_selectedStudent?.parentUser != null) {
      return _selectedStudent!.parentUser;
    }
    for (final child in studentdata) {
      if (child.parentUser != null) {
        return child.parentUser;
      }
    }
    return null;
  }

  String _studentName(StudentdataData student) {
    final String raw = student.name?.trim() ?? '';
    return raw.isNotEmpty ? raw : 'Child #${student.id}';
  }

  String _classDivisionLabel(StudentdataData student) {
    final String className =
    student.schoolClass?.name?.trim().isNotEmpty == true
        ? student.schoolClass!.name!.trim()
        : 'Class ${student.classid}';
    final String divisionName =
    student.divisionInfo?.name?.trim().isNotEmpty == true
        ? student.divisionInfo!.name!.trim()
        : 'Div ${student.division}';
    return '$className - $divisionName';
  }

  String _statusLabel(int status) => status == 1 ? 'Active' : 'Inactive';

  String _formatDateString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '-';
    final DateTime? parsed = DateTime.tryParse(raw.trim())?.toLocal();
    if (parsed == null) return raw.trim();
    return DateFormat('dd MMM yyyy').format(parsed);
  }

  ChildAcademicDetails _detailsForStudent(StudentdataData student) {
    if (_sampleDetailsById.containsKey(student.id)) {
      return _sampleDetailsById[student.id]!;
    }
    final int idx = studentdata.indexOf(student);
    return idx == 1 ? _sampleDetailsById[2]! : _sampleDetailsById[1]!;
  }

  Color _attendanceColor(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return Colors.green;
      case 'absent':
        return Colors.red;
      case 'late':
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  String _formatMarks(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final StudentdataDataParentUser? parent = _resolveParentUser();
    final StudentdataData? student = _selectedStudent;
    final ChildAcademicDetails? details =
    student != null ? _detailsForStudent(student) : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parent & Child Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildParentContactCard(parent, student),
          const SizedBox(height: 16),
          if (studentdata.isNotEmpty)
            DropdownButtonFormField<StudentdataData>(
              value: _selectedStudent,
              decoration: const InputDecoration(
                labelText: 'Select Child',
                prefixIcon: Icon(Icons.child_care_outlined),
                border: OutlineInputBorder(),
              ),
              items: studentdata
                  .map(
                    (child) => DropdownMenuItem<StudentdataData>(
                  value: child,
                  child: Text(
                    '${_studentName(child)} (${_classDivisionLabel(child)})',
                  ),
                ),
              )
                  .toList(),
              onChanged: (StudentdataData? newValue) {
                if (newValue == null || newValue == _selectedStudent) return;
                setState(() {
                  _selectedStudent = newValue;
                });
              },
            )
          else
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No children found for this parent account.'),
              ),
            ),
          if (student != null && details != null) ...[
            const SizedBox(height: 16),
            _buildProfileCard(student, details),
            const SizedBox(height: 16),
            _buildAttendanceCard(details),
            const SizedBox(height: 16),
            _buildExamMarksSection(details),
          ],
        ],
      ),
    );
  }

  Widget _buildParentContactCard(
      StudentdataDataParentUser? parent,
      StudentdataData? student,
      ) {
    final String parentName = parent?.name?.trim().isNotEmpty == true
        ? parent!.name!.trim()
        : 'Parent';
    final int? parentId = parent?.id ?? student?.parentId;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  child: Text(
                    parentName.characters.first.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Parent Contact',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        parentName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                if (parentId != null && parentId > 0)
                  Chip(
                    label: Text(
                      'ID #$parentId',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
            if (parent?.mobile?.trim().isNotEmpty == true ||
                parent?.email?.trim().isNotEmpty == true) ...[
              const Divider(height: 20),
              if (parent?.mobile?.trim().isNotEmpty == true)
                _infoRow('Mobile', parent!.mobile!.trim()),
              if (parent?.email?.trim().isNotEmpty == true)
                _infoRow('Email', parent!.email!.trim()),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(
      StudentdataData student,
      ChildAcademicDetails details,
      ) {
    final String name = _studentName(student);
    final String classDivision = _classDivisionLabel(student);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  child: Text(
                    name.characters.first.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$classDivision  •  ${details.rollNumber}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(
                    _statusLabel(student.status),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _infoRow('Student ID', student.id.toString()),
            _infoRow('Class / Division', classDivision),
            _infoRow('Joined Date', _formatDateString(student.createdAt)),
            _infoRow('Blood Group', details.bloodGroup),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceCard(ChildAcademicDetails details) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Attendance Details',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Chip(
                  label: Text(
                    '${details.attendancePercentage.toStringAsFixed(1)}% Present',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _statTile(
                    'Present',
                    details.presentDays.toString(),
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _statTile(
                    'Absent',
                    details.absentDays.toString(),
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _statTile(
                    'Late',
                    details.lateDays.toString(),
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _statTile(
                    'Total',
                    details.totalDays.toString(),
                    Colors.blueGrey,
                  ),
                ),
              ],
            ),
            if (details.recentAttendance.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text(
                'Recent Log',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              ...details.recentAttendance.map(
                    (record) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.circle,
                    size: 12,
                    color: _attendanceColor(record.status),
                  ),
                  title: Text(
                    DateFormat('dd MMM yyyy').format(record.date),
                    style: const TextStyle(fontSize: 13),
                  ),
                  subtitle: record.note != null && record.note!.isNotEmpty
                      ? Text(
                    record.note!,
                    style: const TextStyle(fontSize: 12),
                  )
                      : null,
                  trailing: Text(
                    record.status,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _attendanceColor(record.status),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statTile(String label, String count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildExamMarksSection(ChildAcademicDetails details) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Exam Mark List & Teacher Remarks',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...details.examMarks.map(
              (mark) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          mark.subject,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${_formatMarks(mark.marksObtained)} / ${_formatMarks(mark.maxMarks)} (${mark.percentage.toStringAsFixed(0)}%)',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    mark.examName,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Teacher Remarks: ${mark.teacherRemarks}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}