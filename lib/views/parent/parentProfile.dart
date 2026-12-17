import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:momsonteaching_app/data/model_datas/examlist_entity.dart';
import 'package:momsonteaching_app/data/model_datas/mark_list_entity.dart';

import '../../data/model_datas/parent_child_attendance_entity.dart';
import '../../data/model_datas/studentdata_entity.dart';
import '../../data/services/StudentServices.dart';
import '../utilities/utils.dart';

class ParentProfileScreen extends StatefulWidget {
  const ParentProfileScreen({super.key});

  @override
  State<ParentProfileScreen> createState() => _ParentProfileScreenState();
}

class _ParentProfileScreenState extends State<ParentProfileScreen> {
  final List<StudentdataData> studentdata = [];
  final List<ParentChildAttendanceData> attendanceRecords = [];
  final List<ExamlistData> examList = [];
  final List<MarkListData> markListRecords = [];

  late final List<int> _yearOptions;
  late int _selectedExamYear;

  StudentdataData? _selectedStudent;
  ExamlistData? _selectedExam;
  int? _selectedMonth; // 1..12
  int? _selectedYear; // attendance month/year filter
  bool _isLoaderShowing = false;

  final Map<int, String> _bloodGroupByStudentId = {
    1: 'B+',
    2: 'O+',
  };

  @override
  void initState() {
    super.initState();
    final int currentYear = DateTime.now().year;
    final int startYear = currentYear - 1;
    final int endYear = currentYear + 5;
    _yearOptions = List.generate(
      endYear - startYear + 1,
          (index) => startYear + index,
    );
    _selectedExamYear = _yearOptions.contains(currentYear)
        ? currentYear
        : _yearOptions.first;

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

  T? _safeRead<T>(dynamic target, T? Function(dynamic d) reader) {
    if (target == null) return null;
    try {
      return reader(target);
    } on NoSuchMethodError {
      return null;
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

        await Future.wait([
          getStudentAttendance(),
          getStudentExams(),
        ]);
      }
    } catch (e) {
      debugPrint('getParentChildren error: $e');
      _hideLoader();
    }
  }

  Future<void> getStudentAttendance() async {
    final StudentdataData? student = _selectedStudent;
    if (student == null) return;

    final String studentId = student.id.toString();

    _showLoader();

    try {
      final ParentChildAttendanceEntity entity =
      await StudentService().getAttendanceByStudent(
        studentId,
        month: _selectedMonth,
        year: _selectedYear,
      );
      _hideLoader();

      if (!mounted) return;

      final List<ParentChildAttendanceData> fetched =
      (entity.success && entity.data != null) ? entity.data! : [];

      setState(() {
        attendanceRecords
          ..clear()
          ..addAll(fetched);
      });
    } catch (e) {
      debugPrint('getStudentAttendance error: $e');
      _hideLoader();
    }
  }

  List<ExamlistData> _mergeExams(
      List<ExamlistData> primary,
      List<ExamlistData> secondary,
      ) {
    final List<ExamlistData> merged = [];
    final Set<dynamic> seenIds = {};

    for (final exam in [...primary, ...secondary]) {
      final dynamic id = exam.id;
      if (id != null && id != 0) {
        if (seenIds.add(id)) {
          merged.add(exam);
        }
      } else {
        merged.add(exam);
      }
    }

    return merged;
  }

  Future<void> getStudentExams() async {
    final StudentdataData? student = _selectedStudent;
    if (student == null) return;

    final String studentId = student.id.toString();
    final String classId = student.classid.toString();
    final String divisionId = student.division.toString();

    _showLoader();

    try {
      final results = await Future.wait([
        StudentService().getExamsByStudent(
          studentId,
          year: _selectedExamYear,
        ),
        StudentService().getExamsByClassAndDivision(
          classId: classId,
          divisionId: divisionId,
          year: _selectedExamYear,
        ),
      ]);

      final ExamlistEntity studentEntity = results[0];
      final ExamlistEntity classEntity = results[1];

      final List<ExamlistData> studentExams =
      (studentEntity.success && studentEntity.data != null)
          ? studentEntity.data!
          : [];
      final List<ExamlistData> classExams =
      (classEntity.success && classEntity.data != null)
          ? classEntity.data!
          : [];

      final List<ExamlistData> combined = _mergeExams(studentExams, classExams);

      _hideLoader();

      if (!mounted) return;

      final ExamlistData? nextExam = combined.isNotEmpty ? combined.first : null;

      setState(() {
        examList
          ..clear()
          ..addAll(combined);
        _selectedExam = nextExam;
        if (nextExam == null) {
          markListRecords.clear();
        }
      });

      if (nextExam != null) {
        await getExamMarkList(nextExam);
      }
    } catch (e) {
      debugPrint('getStudentExams error: $e');
      _hideLoader();
    }
  }

  Future<void> getExamMarkList(ExamlistData exam) async {
    final StudentdataData? student = _selectedStudent;
    final dynamic examIdRaw = exam.id;
    if (examIdRaw == null) return;

    _showLoader();

    try {
      final MarkListEntity entity = await StudentService().getMarkListByExam(
        examIdRaw.toString(),
          studentId: _selectedStudent!.id.toString()
      );
      _hideLoader();

      if (!mounted) return;

      final List<MarkListData> allFetched =
      (entity.success && entity.data != null) ? entity.data! : [];

      final int? selectedStudentId = student?.id;
      final List<MarkListData> matchingStudent = selectedStudentId != null
          ? allFetched.where((item) {
        final dynamic rawSid = _safeRead(item, (d) => d.studentId) ??
            _safeRead(item, (d) => d.student_id);
        final int? sid = int.tryParse(rawSid?.toString() ?? '');
        return sid == selectedStudentId;
      }).toList()
          : allFetched;

      setState(() {
        markListRecords
          ..clear()
          ..addAll(matchingStudent.isNotEmpty ? matchingStudent : allFetched);
      });
    } catch (e) {
      debugPrint('getExamMarkList error: $e');
      _hideLoader();
    }
  }

  Future<void> _pickMonthAndYear() async {
    final DateTime now = DateTime.now();
    int tempMonth = _selectedMonth ?? now.month;
    int tempYear = _selectedYear ?? now.year;
    final List<int> years = List.generate(7, (i) => now.year - 4 + i);

    final bool? applied = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Select Month & Year'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: tempMonth,
                    decoration: const InputDecoration(
                      labelText: 'Month',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(12, (index) {
                      final int monthNum = index + 1;
                      final String label = DateFormat.MMMM()
                          .format(DateTime(2000, monthNum, 1));
                      return DropdownMenuItem<int>(
                        value: monthNum,
                        child: Text(label),
                      );
                    }),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => tempMonth = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: years.contains(tempYear) ? tempYear : years.first,
                    decoration: const InputDecoration(
                      labelText: 'Year',
                      border: OutlineInputBorder(),
                    ),
                    items: years
                        .map(
                          (yr) => DropdownMenuItem<int>(
                        value: yr,
                        child: Text(yr.toString()),
                      ),
                    )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => tempYear = value);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );

    if (applied != true || !mounted) return;

    setState(() {
      _selectedMonth = tempMonth;
      _selectedYear = tempYear;
    });
    await getStudentAttendance();
  }

  Future<void> _clearMonthYearFilter() async {
    if (_selectedMonth == null && _selectedYear == null) return;
    setState(() {
      _selectedMonth = null;
      _selectedYear = null;
    });
    await getStudentAttendance();
  }

  String get _monthYearLabel {
    if (_selectedMonth != null && _selectedYear != null) {
      final String monthName =
      DateFormat.MMM().format(DateTime(_selectedYear!, _selectedMonth!, 1));
      return '$monthName $_selectedYear';
    }
    if (_selectedMonth != null) {
      return DateFormat.MMMM().format(DateTime(2000, _selectedMonth!, 1));
    }
    if (_selectedYear != null) {
      return _selectedYear.toString();
    }
    return 'All Months';
  }

  int _intFlag(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  double _parseDouble(dynamic value, {double fallback = 0}) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }

  int get _presentCount =>
      attendanceRecords.where((r) => _intFlag(r.present) == 1).length;

  int get _absentCount =>
      attendanceRecords.where((r) => _intFlag(r.absent) == 1).length;

  int get _lateCount =>
      attendanceRecords.where((r) => _intFlag(r.late) == 1).length;

  int get _totalAttendanceCount => attendanceRecords.length;

  List<ParentChildAttendanceData> get _absentRecords =>
      attendanceRecords.where((r) => _intFlag(r.absent) == 1).toList();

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

  String _examTitle(ExamlistData exam) {
    final String name = exam.name?.trim() ?? '';
    if (name.isNotEmpty) return name;
    return 'Exam #${exam.id}';
  }

  String _markRecordLabel(MarkListData mark, int index) {
    final dynamic subjectObj = _safeRead(mark, (d) => d.subject) ??
        _safeRead(mark, (d) => d.subjectData) ??
        _safeRead(mark, (d) => d.subject_data);

    final String? nestedName = _safeRead(subjectObj, (s) => s.name?.toString());
    if (nestedName != null && nestedName.trim().isNotEmpty) {
      return nestedName.trim();
    }

    final String? directName = _safeRead(mark, (d) => d.subjectName?.toString()) ??
        _safeRead(mark, (d) => d.subject_name?.toString());
    if (directName != null && directName.trim().isNotEmpty) {
      return directName.trim();
    }

    final dynamic markId = _safeRead(mark, (d) => d.id);
    if (markId != null && markId.toString().trim().isNotEmpty) {
      return 'Mark Entry #${markId.toString().trim()}';
    }

    return 'Mark Entry #${index + 1}';
  }

  double _givenMarkValue(MarkListData mark) {
    final dynamic raw = _safeRead(mark, (d) => d.givenMark) ??
        _safeRead(mark, (d) => d.given_mark) ??
        _safeRead(mark, (d) => d.markObtained) ??
        _safeRead(mark, (d) => d.mark_obtained) ??
        _safeRead(mark, (d) => d.marks) ??
        _safeRead(mark, (d) => d.mark) ??
        0;
    return _parseDouble(raw);
  }

  double _markMaxValue(MarkListData mark) {
    final dynamic raw = _safeRead(mark, (d) => d.maxMarks) ??
        _safeRead(mark, (d) => d.max_marks) ??
        _safeRead(mark, (d) => d.totalMark) ??
        _safeRead(mark, (d) => d.total_mark) ??
        _safeRead(_selectedExam, (e) => e.totalMark) ??
        _safeRead(_selectedExam, (e) => e.total_mark) ??
        100;
    return _parseDouble(raw, fallback: 100);
  }

  String _markRemarksValue(MarkListData mark) {
    final dynamic raw = _safeRead(mark, (d) => d.remarks) ??
        _safeRead(mark, (d) => d.remark) ??
        _safeRead(mark, (d) => d.teacherRemarks) ??
        _safeRead(mark, (d) => d.teacher_remarks);
    final String text = raw?.toString().trim() ?? '';
    return text.isNotEmpty ? text : 'No remarks provided.';
  }

  String _statusLabel(int status) => status == 1 ? 'Active' : 'Inactive';

  String _formatDateString(String? raw, {String pattern = 'dd MMM yyyy'}) {
    if (raw == null || raw.trim().isEmpty) return '-';
    final DateTime? parsed = DateTime.tryParse(raw.trim())?.toLocal();
    if (parsed == null) return raw.trim();
    return DateFormat(pattern).format(parsed);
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

    return Scaffold(
      appBar: AppBar(
        title:  Text('Parent & Child Profile',style: TextStyle(fontSize: 15),),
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
                Future.wait([
                  getStudentAttendance(),
                  getStudentExams(),
                ]);
              },
            )
          else
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No children found for this parent account.'),
              ),
            ),
          if (student != null) ...[
            const SizedBox(height: 16),
            _buildProfileCard(student),
            const SizedBox(height: 16),
            _buildAttendanceCard(),
            const SizedBox(height: 16),
            _buildExamMarksSection(),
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

  Widget _buildProfileCard(StudentdataData student) {
    final String name = _studentName(student);
    final String classDivision = _classDivisionLabel(student);
    final String bloodGroup = _bloodGroupByStudentId[student.id] ?? '-';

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
                        classDivision,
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
            _infoRow('Blood Group', bloodGroup),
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

  Widget _buildAttendanceCard() {
    final double percentage = _totalAttendanceCount > 0
        ? (_presentCount / _totalAttendanceCount) * 100
        : 0;
    final bool hasMonthYearFilter =
        _selectedMonth != null || _selectedYear != null;
    final List<ParentChildAttendanceData> absents = _absentRecords;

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
                    '${percentage.toStringAsFixed(1)}% Present',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_month, size: 16),
                    label: Text('Period: $_monthYearLabel'),
                    onPressed: _pickMonthAndYear,
                  ),
                ),
                if (hasMonthYearFilter) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Clear month/year filter',
                    icon: const Icon(Icons.close),
                    onPressed: _clearMonthYearFilter,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _statTile(
                    'Total',
                    _totalAttendanceCount.toString(),
                    Colors.blueGrey,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _statTile(
                    'Present',
                    _presentCount.toString(),
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _statTile(
                    'Absent',
                    _absentCount.toString(),
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _statTile(
                    'Late',
                    _lateCount.toString(),
                    Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Absent Dates (${absents.length})',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            if (absents.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  'No absent dates found for this selection.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              )
            else
              ...absents.map(
                    (record) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.event_busy,
                    size: 18,
                    color: Colors.red,
                  ),
                  title: Text(
                    _formatDateString(
                      record.createdAt?.toString(),
                      pattern: 'dd MMM yyyy',
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    _formatDateString(
                      record.createdAt?.toString(),
                      pattern: 'hh:mm a',
                    ),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: const Text(
                    'Absent',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ),
              ),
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

  Widget _buildExamMarksSection() {
    final String selectedExamName =
    _selectedExam != null ? _examTitle(_selectedExam!) : 'Exam';
    final String? examConductDate = _selectedExam?.conductDate?.toString();
    final String? examDescription = _selectedExam?.description?.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Exam Mark List & Teacher Remarks',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<int>(
          value: _selectedExamYear,
          decoration: const InputDecoration(
            labelText: 'Select Year',
            prefixIcon: Icon(Icons.calendar_today_outlined),
            border: OutlineInputBorder(),
          ),
          items: _yearOptions
              .map(
                (yr) => DropdownMenuItem<int>(
              value: yr,
              child: Text(yr.toString()),
            ),
          )
              .toList(),
          onChanged: (int? newYear) {
            if (newYear == null || newYear == _selectedExamYear) return;
            setState(() {
              _selectedExamYear = newYear;
            });
            getStudentExams();
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<ExamlistData>(
          value: _selectedExam,
          decoration: const InputDecoration(
            labelText: 'Select Exam',
            prefixIcon: Icon(Icons.assignment_outlined),
            border: OutlineInputBorder(),
          ),
          items: examList
              .map(
                (exam) => DropdownMenuItem<ExamlistData>(
              value: exam,
              child: Text(_examTitle(exam)),
            ),
          )
              .toList(),
          onChanged: examList.isEmpty
              ? null
              : (ExamlistData? newExam) {
            if (newExam == null || newExam == _selectedExam) return;
            setState(() {
              _selectedExam = newExam;
            });
            getExamMarkList(newExam);
          },
        ),
        const SizedBox(height: 10),
        if (examList.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                'No exams found for $_selectedExamYear.',
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ),
          )
        else if (markListRecords.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                'No mark list records found for $selectedExamName.',
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ),
          )
        else
          ...markListRecords.asMap().entries.map((entry) {
            final int index = entry.key;
            final MarkListData mark = entry.value;
            final String title = _markRecordLabel(mark, index);
            final double givenMark = _givenMarkValue(mark);
            final double maxMarks = _markMaxValue(mark);
            final double percentage =
            maxMarks > 0 ? (givenMark / maxMarks) * 100 : 0;
            final String remarks = _markRemarksValue(mark);

            return Card(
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
                            title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          'Given Mark: ${_formatMarks(givenMark)} / ${_formatMarks(maxMarks)} (${percentage.toStringAsFixed(0)}%)',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      examConductDate != null && examConductDate.trim().isNotEmpty
                          ? '$selectedExamName  •  ${examConductDate.trim()}'
                          : selectedExamName,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    if (examDescription != null &&
                        examDescription.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        examDescription.trim(),
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Teacher Remarks: $remarks',
                        style: const TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}