import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/model_datas/important_notes_entity.dart';
import '../../data/model_datas/studentdata_entity.dart';
import '../../data/services/StudentServices.dart';
import '../utilities/apicredentials.dart';
import '../utilities/utils.dart';

class ParentAcademicsScreen extends StatefulWidget {
  final String? studentId;
  final String childName;

  const ParentAcademicsScreen({
    super.key,
    this.studentId,
    this.childName = 'Student Name',
  });

  @override
  State<ParentAcademicsScreen> createState() => _ParentAcademicsScreenState();
}

class _ParentAcademicsScreenState extends State<ParentAcademicsScreen> {
  final List<StudentdataData> studentdata = [];
  final List<ImportantNotesData> importantNotesList = [];

  StudentdataData? _selectedStudent;
  bool _isLoaderShowing = false;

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

        await getImportantNotesData();
      }
    } catch (e) {
      debugPrint('getParentChildren error: $e');
      _hideLoader();
    }
  }

  Future<void> getImportantNotesData() async {
    final StudentdataData? student = _selectedStudent;
    if (student == null) return;

    _showLoader();

    try {
      final String classId = student.classid?.toString() ?? '';
      final String divisionId = student.division?.toString() ?? '';
      final String studentId = student.id?.toString() ?? '';

      final List<ImportantNotesData> combinedNotes = [];

      if (divisionId.isNotEmpty && classId.isNotEmpty) {
        final ImportantNotesEntity divisionEntity = await StudentService()
            .getImportantNotesByDivision(divisionId, classId);
        if (divisionEntity.success &&
            divisionEntity.data != null &&
            divisionEntity.data!.isNotEmpty) {
          combinedNotes.addAll(divisionEntity.data!);
        }
      }

      if (studentId.isNotEmpty) {
        final ImportantNotesEntity studentEntity =
        await StudentService().getImportantNotesByStudent(studentId);
        if (studentEntity.success &&
            studentEntity.data != null &&
            studentEntity.data!.isNotEmpty) {
          combinedNotes.addAll(studentEntity.data!);
        }
      }

      final Set<String> seenIds = <String>{};
      final List<ImportantNotesData> uniqueNotes = [];
      for (final item in combinedNotes) {
        final String? itemId = item.id?.toString();
        if (itemId != null && itemId.isNotEmpty) {
          if (seenIds.add(itemId)) {
            uniqueNotes.add(item);
          }
        } else {
          uniqueNotes.add(item);
        }
      }

      _hideLoader();

      if (!mounted) return;
      setState(() {
        importantNotesList
          ..clear()
          ..addAll(uniqueNotes);
      });
    } catch (e) {
      debugPrint('getImportantNotesData error: $e');
      _hideLoader();
    }
  }

  Future<void> openAttachmentUrl(BuildContext context, String rawUrl) async {
    final Uri? uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || !uri.hasScheme) return;

    try {
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open attachment link')),
        );
      }
    } catch (e) {
      debugPrint('launchUrl error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open attachment')),
        );
      }
    }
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

  @override
  Widget build(BuildContext context) {
    final String activeChildName =
        _selectedStudent?.name?.toString() ?? widget.childName;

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
              getImportantNotesData();
            },
          ),
        const SizedBox(height: 16),
        Text(
          'Study Materials & Notes — $activeChildName',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (importantNotesList.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No study materials or important notes found.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: importantNotesList.length,
            itemBuilder: (context, index) {
              final item = importantNotesList[index];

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

              final String filePath = item.files?.toString().trim() ?? '';
              final String rootUrl = ApiMethodeCredentials.baseurl
                  .replaceFirst(RegExp(r'/api/?$'), '/');
              final String fullFileUrl = filePath.isEmpty
                  ? ''
                  : (filePath.startsWith('http')
                  ? filePath
                  : '${rootUrl}storage/$filePath');

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title?.toString() ?? 'Untitled Note',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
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
                          style:
                          const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                      if (item.description != null &&
                          item.description.toString().trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(item.description.toString()),
                      ],
                      if (fullFileUrl.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.attach_file),
                          label: const Text('View Attachment'),
                          onPressed: () =>
                              openAttachmentUrl(context, fullFileUrl),
                        ),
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