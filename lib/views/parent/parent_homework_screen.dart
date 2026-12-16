import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/model_datas/home_work_list_entity.dart';
import '../../data/model_datas/studentdata_entity.dart';
import '../../data/services/StudentServices.dart';
import '../../data/web/api_helper.dart' ;
import '../utilities/apicredentials.dart';
import '../utilities/utils.dart';
import 'homework_scanner_screen.dart';

class StaticHomeworkItem {
  final String id;
  final String studentId;
  final String subject;
  final String title;
  final String description;
  final DateTime dueDate;
  final bool isSubmitted;
  final bool isLocked;
  final String? teacherFeedback;

  const StaticHomeworkItem({
    required this.id,
    required this.studentId,
    required this.subject,
    required this.title,
    required this.description,
    required this.dueDate,
    this.isSubmitted = false,
    this.isLocked = false,
    this.teacherFeedback,
  });
}

class ParentHomeworkScreen extends StatefulWidget {
  final String? studentId;

  const ParentHomeworkScreen({
    super.key,
    this.studentId,
  });

  @override
  State<ParentHomeworkScreen> createState() => _ParentHomeworkScreenState();
}

class _ParentHomeworkScreenState extends State<ParentHomeworkScreen> {


  StudentdataData? _selectedStudent;
  final List<StudentdataData> studentdata = [];
  final List<HomeWorkListData> homeworkList = [];
  bool _isLoaderShowing = false;
  final List<StaticHomeworkItem> _homeworks = [
    StaticHomeworkItem(
      id: 'HW-101',
      studentId: 'S-01',
      subject: 'Mathematics',
      title: 'Fractions & Decimals Worksheet',
      description: 'Complete exercises 4.1 to 4.3 in the workbook and scan all pages.',
      dueDate: DateTime.now().add(const Duration(days: 2)),
      isSubmitted: false,
      isLocked: false,
    ),
    StaticHomeworkItem(
      id: 'HW-102',
      studentId: 'S-01',
      subject: 'English',
      title: 'Descriptive Paragraph Writing',
      description: 'Write a 150-word paragraph on a memorable family trip.',
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
      isSubmitted: true,
      isLocked: false,
      teacherFeedback: 'Good vocabulary and clear structure.',
    ),
    StaticHomeworkItem(
      id: 'HW-103',
      studentId: 'S-01',
      subject: 'Science',
      title: 'Plant Parts & Photosynthesis Diagram',
      description: 'Draw and label a leaf diagram showing stomata and chloroplasts.',
      dueDate: DateTime.now().subtract(const Duration(days: 5)),
      isSubmitted: false,
      isLocked: true,
    ),
  ];

  List<StaticHomeworkItem> get _filteredHomeworks {
    if (widget.studentId == null || widget.studentId!.isEmpty) {
      return _homeworks;
    }
    final matching =
    _homeworks.where((item) => item.studentId == widget.studentId).toList();
    return matching.isNotEmpty ? matching : _homeworks;
  }


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        getParentChildren();
      }
    });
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

         await getHomeworkData();
        // await getExamLinks();
      }
    } catch (e) {
      debugPrint('getParentChildren error: $e');
      _hideLoader();
    }
  }

  Future<void> getHomeworkData() async {
    final StudentdataData? student = _selectedStudent;
    if (student == null) return;

    _showLoader();

    try {
      final String classId = student.classid?.toString() ?? '';
      final String divisionId = student.division?.toString() ?? '';
      final String studentId = student.id?.toString() ?? '';

      final List<HomeWorkListData> combinedHomework = [];

      if (divisionId.isNotEmpty && classId.isNotEmpty) {
        final HomeWorkListEntity divisionEntity =
        await StudentService().getHomeworkByDivision(divisionId, classId);
        if (divisionEntity.success &&
            divisionEntity.data != null &&
            divisionEntity.data!.isNotEmpty) {
          combinedHomework.addAll(divisionEntity.data!);
        }
      }

      if (studentId.isNotEmpty) {
        final HomeWorkListEntity studentEntity =
        await StudentService().getHomeworkByStudent(studentId);
        if (studentEntity.success &&
            studentEntity.data != null &&
            studentEntity.data!.isNotEmpty) {
          combinedHomework.addAll(studentEntity.data!);
        }
      }

      final Set<String> seenIds = <String>{};
      final List<HomeWorkListData> uniqueHomework = [];
      for (final item in combinedHomework) {
        final String? itemId = item.id?.toString();
        if (itemId != null && itemId.isNotEmpty) {
          if (seenIds.add(itemId)) {
            uniqueHomework.add(item);
          }
        } else {
          uniqueHomework.add(item);
        }
      }

      _hideLoader();

      if (!mounted) return;
      setState(() {
        homeworkList
          ..clear()
          ..addAll(uniqueHomework);
      });
    } catch (e) {
      debugPrint('getHomeworkData error: $e');
      _hideLoader();
    }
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



  @override
  Widget build(BuildContext context) {
    final items = _filteredHomeworks;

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

        });

         getHomeworkData();

      },
    ),
    const SizedBox(height: 16),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: homeworkList.length,
            itemBuilder: (context, index) {
              final item = homeworkList[index];

              final String className = item.schoolClass?.name?.toString() ?? '';
              final String divisionName = item.division?.name?.toString() ?? '';
              final String classLabel = [className, divisionName]
                  .where((part) => part.trim().isNotEmpty)
                  .join(' - ');

              final DateTime? parsedCreated = item.createdAt != null
                  ? DateTime.tryParse(item.createdAt.toString())?.toLocal()
                  : null;
              final String formattedDate = parsedCreated != null
                  ? DateFormat('dd MMM yyyy, hh:mm a').format(parsedCreated)
                  : (item.createdAt?.toString() ?? '');

              final bool isCompleted =
                  item.completionStatus == 3 || item.completionStatus.toString() == '3';

              final String filePath = item.file?.toString().trim() ?? '';
              final String fullFileUrl = ApiMethodeCredentials.homeworkbaseurl+filePath;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              item.title?.toString() ?? 'Untitled Homework',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Chip(
                            label: Text(
                              isCompleted ? 'Completed' : 'Pending',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      if (classLabel.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Class: $classLabel',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      if (formattedDate.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          formattedDate,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                      if (item.description != null &&
                          item.description.toString().trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(item.description.toString()),
                      ],
                      if (item.remarks != null &&
                          item.remarks.toString().trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Remarks: ${item.remarks}',
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                      ],
                      if (fullFileUrl.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.attach_file),
                          label: const Text('View Attachment'),
                          onPressed: () async {
                            final Uri uri = Uri.parse(fullFileUrl);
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
          )

    ]);


  }
}