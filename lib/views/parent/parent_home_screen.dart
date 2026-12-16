import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:momsonteaching_app/data/model_datas/classmeeting_entity.dart';
import 'package:momsonteaching_app/data/services/StudentServices.dart';
import 'package:momsonteaching_app/views/utilities/utils.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/model_datas/examlist_entity.dart';
import '../../data/model_datas/studentdata_entity.dart';

class ParentClassItem {
  final String subject;
  final String teacherName;
  final String attendanceLabel;
  final DateTime startTime;
  final String? topicTaught;
  final String? dailyRemark;
  final String? meetLink;

  const ParentClassItem({
    required this.subject,
    required this.teacherName,
    required this.attendanceLabel,
    required this.startTime,
    this.topicTaught,
    this.dailyRemark,
    this.meetLink,
  });
}

class ParentHomeScreen extends StatefulWidget {
  final String childName;
  final String gradeClass;
  final List<String> subjects;
  final int pendingHomeworkCount;
  final double feeDue;
  final List<ParentClassItem> sessions;

  const ParentHomeScreen({
    super.key,
    this.childName = 'Student Name',
    this.gradeClass = 'Grade / Class',
    this.subjects = const [],
    this.pendingHomeworkCount = 0,
    this.feeDue = 0,
    this.sessions = const [],
  });

  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  final List<StudentdataData> studentdata = [];
  final List<ClassmeetingData> classmeeting = [];
  final List<ExamlistData> examList = [];

  StudentdataData? _selectedStudent;
  bool _isLoaderShowing = false;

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

        await getClassmeeting();
        await getExamLinks();
      }
    } catch (e) {
      debugPrint('getParentChildren error: $e');
      _hideLoader();
    }
  }

  Future<void> getClassmeeting() async {
    final StudentdataData? student = _selectedStudent;
    if (student == null) return;

    _showLoader();

    try {
      final String classId = student.classid?.toString() ?? '';
      final String divisionId = student.division?.toString() ?? '';
      final String studentId = student.id?.toString() ?? '';

      final List<ClassmeetingData> combinedMeetings = [];

      // 1. Class + division meetings
      if (classId.isNotEmpty && divisionId.isNotEmpty) {
        final ClassmeetingEntity classEntity =
        await StudentService().getMeetinglinks(classId, divisionId);
        if (classEntity.success &&
            classEntity.data != null &&
            classEntity.data!.isNotEmpty) {
          combinedMeetings.addAll(classEntity.data!);
        }
      }

      // 2. Student-specific meetings (also fetched if present)
      if (studentId.isNotEmpty) {
        final ClassmeetingEntity studentEntity =
        await StudentService().getMeetinglinksByStudent(studentId);
        if (studentEntity.success &&
            studentEntity.data != null &&
            studentEntity.data!.isNotEmpty) {
          combinedMeetings.addAll(studentEntity.data!);
        }
      }

      // Optional: avoid duplicates if `id` is available on ClassmeetingData
      final Set<String> seenIds = <String>{};
      final List<ClassmeetingData> uniqueMeetings = [];
      for (final item in combinedMeetings) {
        final String? itemId = item.id?.toString();
        if (itemId != null && itemId.isNotEmpty) {
          if (seenIds.add(itemId)) {
            uniqueMeetings.add(item);
          }
        } else {
          uniqueMeetings.add(item);
        }
      }

      _hideLoader();

      if (!mounted) return;
      setState(() {
        classmeeting
          ..clear()
          ..addAll(uniqueMeetings);
      });
    } catch (e) {
      debugPrint('getClassmeeting error: $e');
      _hideLoader();
    }
  }

  Future<void> getExamLinks() async {
    final StudentdataData? student = _selectedStudent;
    if (student == null) return;

    _showLoader();

    try {
      final String classId = student.classid?.toString() ?? '';
      final String divisionId = student.division?.toString() ?? '';
      final String studentId = student.id?.toString() ?? '';

      final List<ExamlistData> combinedExams = [];

      // 1. Division + class exam links (matches getExamLinksByDivision(division_id, class_id))
      if (divisionId.isNotEmpty && classId.isNotEmpty) {
        final ExamlistEntity divisionEntity =
        await StudentService().getExamLinksByDivision(divisionId, classId);
        if (divisionEntity.success &&
            divisionEntity.data != null &&
            divisionEntity.data!.isNotEmpty) {
          combinedExams.addAll(divisionEntity.data!);
        }
      }

      // 2. Student-specific exam links
      if (studentId.isNotEmpty) {
        final ExamlistEntity studentEntity =
        await StudentService().getExamLinksByStudent(studentId);
        if (studentEntity.success &&
            studentEntity.data != null &&
            studentEntity.data!.isNotEmpty) {
          combinedExams.addAll(studentEntity.data!);
        }
      }

      // Optional: remove duplicates if both endpoints return the same exam id
      final Set<String> seenIds = <String>{};
      final List<ExamlistData> uniqueExams = [];
      for (final item in combinedExams) {
        final String? itemId = item.id?.toString();
        if (itemId != null && itemId.isNotEmpty) {
          if (seenIds.add(itemId)) {
            uniqueExams.add(item);
          }
        } else {
          uniqueExams.add(item);
        }
      }

      _hideLoader();

      if (!mounted) return;
      setState(() {
        examList
          ..clear()
          ..addAll(uniqueExams);
      });
    } catch (e) {
      debugPrint('getExamLinks error: $e');
      _hideLoader();
    }
  }


  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (studentdata.isNotEmpty)
          DropdownButtonFormField<StudentdataData>(
            value: _selectedStudent,
            decoration: const InputDecoration(
              labelText: 'Select Student',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
            items: studentdata
                .map(
                  (student) => DropdownMenuItem<StudentdataData>(
                value: student,
                child: Text(student.name?.toString() ?? ''),
              ),
            )
                .toList(),
            onChanged: (StudentdataData? newValue) {
              if (newValue == null || newValue == _selectedStudent) return;
              setState(() {
                _selectedStudent = newValue;
                classmeeting.clear();
                examList.clear();
              });
              getClassmeeting();
              getExamLinks();
            },
          ),
        const SizedBox(height: 16),
        const Text(
          'Upcoming & Recent Classes',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (classmeeting.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('No classes scheduled right now.'),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: classmeeting.length,
            itemBuilder: (context, index) {
              final s = classmeeting[index];
              final DateTime? parsedStart = s.startingTime != null
                  ? DateTime.tryParse(s.startingTime.toString())
                  : null;
              final String formattedTime = parsedStart != null
                  ? DateFormat('dd MMM yyyy, hh:mm a').format(parsedStart)
                  : (s.startingTime?.toString() ?? '');

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (formattedTime.isNotEmpty) Text(formattedTime),
                      if (s.title != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Topic Taught: ${s.title}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                      if (s.description != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Teacher Remark: "${s.description}"',
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                      ],
                      if (s.meetingLink != null &&
                          s.meetingLink.toString().isNotEmpty) ...[
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.video_call),
                          label: const Text('Join Class (Google Meet)'),
                          onPressed: () async {
                            final uri = Uri.parse(s.meetingLink.toString());
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(
                                uri,
                                mode: LaunchMode.externalApplication,
                              );
                            }
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),

        const SizedBox(height: 16),
        const Text(
          'Upcoming & Recent Exams',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        if (examList.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('No exams scheduled .'),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: examList.length,
            itemBuilder: (context, index) {
              final exam = examList[index];
              final DateTime? parsedStart = exam.conductDate != null
                  ? DateTime.tryParse(exam.conductDate.toString())
                  : null;
              final String formattedTime = parsedStart != null
                  ? DateFormat('EEE, dd MMM • hh:mm a').format(parsedStart)
                  : (exam.conductDate?.toString() ?? '');

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (exam.name != null && exam.name.toString().isNotEmpty)
                        Text(
                          exam.name.toString(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      if (formattedTime.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(formattedTime),
                      ],
                      if (exam.description != null &&
                          exam.description.toString().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(exam.description.toString()),
                      ],


                    ],
                  ),
                ),
              );
            },
          ),


      ],
    );
  }
}