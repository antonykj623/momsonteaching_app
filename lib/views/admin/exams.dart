import 'package:flutter/material.dart';

import '../../data/model_datas/examlist_entity.dart';
import '../../data/services/AdminServices.dart';



class ExamListScreen extends StatefulWidget {
  final AdminService? adminService;
  final Future<bool> Function(dynamic exam, Map<String, dynamic> updatedValues)?
  onEditExam;
  final Future<bool> Function(dynamic exam)? onDeleteExam;

  const ExamListScreen({
    super.key,
    this.adminService,
    this.onEditExam,
    this.onDeleteExam,
  });

  @override
  State<ExamListScreen> createState() => _ExamListScreenState();
}

class _ExamListScreenState extends State<ExamListScreen> {
  late final AdminService _adminService;
  late final List<int> _yearOptions;
  late int _selectedYear;

  bool _isLoading = false;
  String? _errorMessage;
  List<dynamic> _exams = const [];
  final Set<String> _busyExamIds = <String>{};

  @override
  void initState() {
    super.initState();
    _adminService = widget.adminService ?? AdminService();

    final int currentYear = DateTime.now().year;
    final int startYear = currentYear - 2;
    final int endYear = currentYear + 3;
    _yearOptions = List<int>.generate(
      endYear - startYear + 1,
          (int i) => startYear + i,
    );
    _selectedYear = _yearOptions.contains(currentYear)
        ? currentYear
        : _yearOptions.first;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _fetchExamsForYear(_selectedYear);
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

  Future<void> _fetchExamsForYear(int year) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final ExamlistEntity entity =
      await _adminService.getExamLinksByStudent(year.toString());

      if (!mounted) return;

      final List<dynamic> rawList =
          (_safeRead(entity, (d) => d.data) as List<dynamic>?) ?? const [];
      final bool? success = _safeRead<bool>(entity, (d) => d.success);
      final String message =
      (_safeRead(entity, (d) => d.message) ?? '').toString().trim();

      setState(() {
        _exams = List<dynamic>.from(rawList);
        _isLoading = false;
        if (rawList.isEmpty) {
          _errorMessage = (success == false && message.isNotEmpty)
              ? message
              : 'No exams found for $year.';
        }
      });
    } catch (e) {
      debugPrint('_fetchExamsForYear error: $e');
      if (!mounted) return;
      setState(() {
        _exams = const [];
        _isLoading = false;
        _errorMessage = 'Failed to load exams for $year.';
      });
    }
  }

  String _examId(dynamic item, int index) {
    final dynamic raw = item is Map
        ? (item['id'] ?? item['exam_id'])
        : (_safeRead(item, (d) => d.id) ?? _safeRead(item, (d) => d.examId));
    final String value = (raw ?? '').toString().trim();
    return value.isNotEmpty ? value : 'index_$index';
  }

  String _examTitle(dynamic item) {
    final dynamic raw = item is Map
        ? (item['title'] ?? item['name'] ?? item['exam_name'] ?? item['subject'])
        : (_safeRead(item, (d) => d.title) ??
        _safeRead(item, (d) => d.name) ??
        _safeRead(item, (d) => d.examName));
    final String value = (raw ?? '').toString().trim();
    return value.isNotEmpty ? value : 'Untitled Exam';
  }

  String _examSubtitle(dynamic item) {
    final dynamic dateRaw = item is Map
        ? (item['exam_date'] ?? item['date'] ?? item['created_at'])
        : (_safeRead(item, (d) => d.examDate) ??
        _safeRead(item, (d) => d.date) ??
        _safeRead(item, (d) => d.createdAt));
    final dynamic linkRaw = item is Map
        ? (item['link'] ?? item['exam_link'] ?? item['url'])
        : (_safeRead(item, (d) => d.link) ??
        _safeRead(item, (d) => d.examLink) ??
        _safeRead(item, (d) => d.url));

    final List<String> parts = [
      if ((dateRaw ?? '').toString().trim().isNotEmpty)
        dateRaw.toString().trim(),
      if ((linkRaw ?? '').toString().trim().isNotEmpty)
        linkRaw.toString().trim(),
    ];
    return parts.join(' • ');
  }

  Future<void> _onEditExam(dynamic item, int index) async {
    final String id = _examId(item, index);
    if (_busyExamIds.contains(id)) return;

    final TextEditingController titleCtrl =
    TextEditingController(text: _examTitle(item));
    final dynamic currentLink = item is Map
        ? (item['link'] ?? item['exam_link'] ?? item['url'] ?? '')
        : (_safeRead(item, (d) => d.link) ??
        _safeRead(item, (d) => d.examLink) ??
        '');
    final TextEditingController linkCtrl =
    TextEditingController(text: currentLink.toString());

    final Map<String, dynamic>? result =
        await showDialog(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text('Edit Exam'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: linkCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Exam Link / URL',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop({
                    'title': titleCtrl.text.trim(),
                    'link': linkCtrl.text.trim(),
                  });
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
        );

    titleCtrl.dispose();
    linkCtrl.dispose();

    if (result == null || !mounted) return;

    setState(() => _busyExamIds.add(id));
    try {
      bool saved = true;
      if (widget.onEditExam != null) {
        saved = await widget.onEditExam!(item, result);
      }

      if (!mounted) return;

      if (saved) {
        if (widget.onEditExam != null) {
          await _fetchExamsForYear(_selectedYear);
        } else {
          setState(() {
            _exams = _exams.map((row) {
              if (_examId(row, _exams.indexOf(row)) != id) return row;
              if (row is Map) {
                return {
                  ...row,
                  'title': result['title'],
                  'link': result['link'],
                };
              }
              return row;
            }).toList();
          });
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Exam updated.')),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _busyExamIds.remove(id));
      }
    }
  }

  Future<void> _onDeleteExam(dynamic item, int index) async {
    final String id = _examId(item, index);
    if (_busyExamIds.contains(id)) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Exam'),
          content: Text('Are you sure you want to delete "${_examTitle(item)}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _busyExamIds.add(id));
    try {
      bool deleted = true;
      if (widget.onDeleteExam != null) {
        deleted = await widget.onDeleteExam!(item);
      }

      if (!mounted) return;

      if (deleted) {
        setState(() {
          _exams = List<dynamic>.from(_exams)..removeAt(index);
          if (_exams.isEmpty) {
            _errorMessage = 'No exams found for $_selectedYear.';
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Exam deleted.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busyExamIds.remove(id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exams'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : () => _fetchExamsForYear(_selectedYear),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: DropdownButtonFormField<int>(
              value: _selectedYear,
              decoration: const InputDecoration(
                labelText: 'Select Year',
                prefixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: _yearOptions
                  .map(
                    (int year) => DropdownMenuItem<int>(
                  value: year,
                  child: Text(year.toString()),
                ),
              )
                  .toList(),
              onChanged: _isLoading
                  ? null
                  : (int? value) {
                if (value == null || value == _selectedYear) return;
                setState(() => _selectedYear = value);
                _fetchExamsForYear(value);
              },
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _exams.isEmpty
                ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _errorMessage ?? 'No exams found for $_selectedYear.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            )
                : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _exams.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (BuildContext context, int index) {
                final dynamic item = _exams[index];
                final String id = _examId(item, index);
                final bool isBusy = _busyExamIds.contains(id);
                final String subtitle = _examSubtitle(item);

                return Card(
                  child: ListTile(
                    title: Text(
                      _examTitle(item),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: subtitle.isNotEmpty
                        ? Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    )
                        : null,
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
                          onPressed: () =>
                              _onEditExam(item, index),
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          onPressed: () =>
                              _onDeleteExam(item, index),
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