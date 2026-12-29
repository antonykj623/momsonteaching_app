import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/model_datas/home_work_list_entity.dart';
import '../../data/model_datas/studentdata_entity.dart';
import '../../data/services/StudentServices.dart';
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
  final ImagePicker _imagePicker = ImagePicker();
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

  String _statusLabel(dynamic status) {
    switch (status?.toString()) {
      case '3':
      case '1':
        return 'Completed';
      case '2':
        return 'In Progress';
      default:
        return 'Pending';
    }
  }

  Future<void> _showUpdateStatusDialog(HomeWorkListData item) async {
    int selectedStatus = int.tryParse(item.completionStatus?.toString() ?? '') ?? 0;
    if (![0, 2, 3].contains(selectedStatus)) {
      selectedStatus = selectedStatus == 1 ? 3 : 0;
    }

    final TextEditingController remarksController = TextEditingController(
      text: item.remarks?.toString() ?? '',
    );

    final bool? updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Update Homework Status'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 0, child: Text('Pending')),
                      DropdownMenuItem(value: 2, child: Text('In Progress')),
                      DropdownMenuItem(value: 3, child: Text('Completed')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedStatus = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: remarksController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Remarks (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (updated != true || !mounted) {
      remarksController.dispose();
      return;
    }

    final String homeworkId = item.id?.toString() ?? '';
    final String studentId = _selectedStudent?.id?.toString() ?? '';
    final String remarks = remarksController.text.trim();
    remarksController.dispose();

    _showLoader();
    try {
      final bool success = await StudentService().updateHomeworkStatus(

       selectedStatus.toString(),
         remarks,
      );
      _hideLoader();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Homework status updated.'
                : 'Could not update homework status.',
          ),
        ),
      );

      if (success) {
        await getHomeworkData();
      }
    } catch (e) {
      debugPrint('updateHomeworkStatus error: $e');
      _hideLoader();
    }
  }

  Future<void> _showUploadCompletedSheet(HomeWorkListData item) async {
    File? selectedFile;
    final TextEditingController remarksController = TextEditingController(
      text: item.remarks?.toString() ?? '',
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            Future<void> pickFrom(ImageSource source) async {
              final XFile? picked = await _imagePicker.pickImage(
                source: source,
                imageQuality: 85,
              );
              if (picked != null) {
                setSheetState(() => selectedFile = File(picked.path));
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Upload Completed Homework',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.title?.toString() ?? 'Homework',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Gallery'),
                          onPressed: () => pickFrom(ImageSource.gallery),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Camera'),
                          onPressed: () => pickFrom(ImageSource.camera),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.document_scanner),
                    label: const Text('Scan Pages'),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HomeworkScannerScreen(homework: item),
                        ),
                      );
                      if (result is File) {
                        setSheetState(() => selectedFile = result);
                      } else if (result is String && result.isNotEmpty) {
                        setSheetState(() => selectedFile = File(result));
                      }
                    },
                  ),
                  if (selectedFile != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.insert_drive_file, size: 18),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            selectedFile!.path.split('/').last,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () =>
                              setSheetState(() => selectedFile = null),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    controller: remarksController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Notes / Remarks',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.cloud_upload),
                    label: const Text('Submit Completed Homework'),
                    onPressed: () async {
                      if (selectedFile == null) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please select or scan a completed homework file first.',
                            ),
                          ),
                        );
                        return;
                      }

                      final File fileToUpload = selectedFile!;
                      final String remarks = remarksController.text.trim();
                      final String homeworkId = item.id?.toString() ?? '';
                      final String studentId =
                          _selectedStudent?.id?.toString() ?? '';

                      Navigator.pop(sheetContext);
                      _showLoader();

                      try {
                        bool ok=true;
                        // final bool ok =
                        // await StudentService().uploadCompletedHomework(
                        //   homeworkId: homeworkId,
                        //   studentId: studentId,
                        //   file: fileToUpload,
                        //   remarks: remarks,
                        // );
                        _hideLoader();

                        if (!mounted) return;
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? 'Completed homework uploaded.'
                                  : 'Failed to upload completed homework.',
                            ),
                          ),
                        );

                        if (ok) {
                          await getHomeworkData();
                        }
                      } catch (e) {
                        debugPrint('uploadCompletedHomework error: $e');
                        _hideLoader();
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    remarksController.dispose();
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

            final String statusText = _statusLabel(item.completionStatus);
            final String filePath = item.file?.toString().trim() ?? '';
            final String fullFileUrl = filePath.isEmpty
                ? ''
                : (filePath.startsWith('http')
                ? filePath
                : '${ApiMethodeCredentials.homeworkbaseurl}$filePath');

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
                            statusText,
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
                        style:
                        const TextStyle(fontSize: 12, color: Colors.grey),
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
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (fullFileUrl.isNotEmpty)
                          OutlinedButton.icon(
                            icon: const Icon(Icons.attach_file),
                            label: const Text('View Attachment'),
                            onPressed: () =>
                                openAttachmentUrl(context, fullFileUrl),
                          ),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.edit_note),
                          label: const Text('Update Status'),
                          onPressed: () => _showUpdateStatusDialog(item),
                        ),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Upload Completed'),
                          onPressed: () => _showUploadCompletedSheet(item),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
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
}