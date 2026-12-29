import 'package:flutter/material.dart';

import '../../data/admin_model/add_class_response_entity.dart';
import '../../data/admin_model/class_models_entity.dart';
import '../../data/services/AdminServices.dart';
import 'classdialog.dart';
import 'editclassdialog.dart';

class SchoolClassesScreen extends StatefulWidget {
  final AdminService? adminService;
  final Future<bool> Function(dynamic item, Map<String, dynamic> values)?
  onEditClass;
  final Future<bool> Function(dynamic item)? onDeleteClass;

  const SchoolClassesScreen({
    super.key,
    this.adminService,
    this.onEditClass,
    this.onDeleteClass,
  });

  @override
  State<SchoolClassesScreen> createState() => _SchoolClassesScreenState();
}

class _SchoolClassesScreenState extends State<SchoolClassesScreen> {
  late final AdminService _adminService;

  bool _isLoading = false;
  String? _errorMessage;
  List<dynamic> _classes = const [];
  final Set<String> _busyIds = <String>{};

  @override
  void initState() {
    super.initState();
    _adminService = widget.adminService ?? AdminService();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _fetchClasses();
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

  Future<void> _fetchClasses() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final ClassModelsEntity entity = await _adminService.getSchoolClasses();
      if (!mounted) return;

      final List<dynamic> rows =
          (_safeRead(entity, (d) => d.data) as List<dynamic>?) ?? const [];
      final bool? success = _safeRead<bool>(entity, (d) => d.success);
      final String message =
      (_safeRead(entity, (d) => d.message) ?? '').toString().trim();

      setState(() {
        _classes = List<dynamic>.from(rows);
        _isLoading = false;
        if (rows.isEmpty) {
          _errorMessage = (success == false && message.isNotEmpty)
              ? message
              : 'No classes found.';
        }
      });
    } catch (e) {
      debugPrint('_fetchClasses error: $e');
      if (!mounted) return;
      setState(() {
        _classes = const [];
        _isLoading = false;
        _errorMessage = 'Failed to load classes.';
      });
    }
  }

  String _classId(dynamic item, int index) {
    final dynamic raw =
    item is Map ? item['id'] : _safeRead(item, (d) => d.id);
    final String value = (raw ?? '').toString().trim();
    return value.isNotEmpty ? value : 'index_$index';
  }

  String _className(dynamic item) {
    final dynamic raw = item is Map
        ? (item['name'] ?? item['title'])
        : _safeRead(item, (d) => d.name);
    final String value = (raw ?? '').toString().trim();
    return value.isNotEmpty ? value : 'Unnamed Class';
  }

  bool _isActive(dynamic item) {
    final dynamic raw = item is Map
        ? (item['status'] ?? 1)
        : (_safeRead(item, (d) => d.status) ?? 1);
    if (raw is bool) return raw;
    if (raw is num) return raw != 0;
    final String normalized = raw.toString().trim().toLowerCase();
    return normalized != '0' && normalized != 'inactive' && normalized != 'false';
  }

  Future<void> _onAddClass() async {
    final ClassModelsEntity? created = await showDialog<ClassModelsEntity>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddClassDialog(adminService: _adminService),
    );

    if (created == null || !mounted) return;

    if (created.success == true) {
      await _fetchClasses();
      if (!mounted) return;
      final String msg = (created.message ?? '').trim();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
          Text(msg.isNotEmpty ? msg : 'School class added successfully.'),
        ),
      );
    }
  }

  Future _openEditClassDialog({
    required String initialName,
    required bool initialActive,
  }) {
    return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => EditClassDialog(
      initialName: initialName,
      initialActive: initialActive,
    ),
    );
  }

  Future<void> _onEditClass(dynamic item, int index) async {
    final String id = _classId(item, index);
    if (_busyIds.contains(id)) return;

    final Map<String, dynamic>? values = await _openEditClassDialog(
      initialName: _className(item),
      initialActive: _isActive(item),
    );
    if (values == null || !mounted) return;

    setState(() => _busyIds.add(id));
    try {
      final String updatedName = (values['name'] ?? '').toString().trim();
      final int updatedStatus = (values['status'] as int?) ?? 1;

      final AddClassResponseEntity response = await _adminService.updateSchoolClass(
        classId: id,
        name: updatedName,
        status: updatedStatus,
      );

      if (!mounted) return;

      final bool isSuccess =
          (_safeRead<bool>(response, (d) => d.success)) ?? false;
      final String message =
      (_safeRead(response, (d) => d.message) ?? '').toString().trim();

      if (!isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message.isNotEmpty ? message : 'Failed to update class.',
            ),
          ),
        );
        return;
      }

      if (widget.onEditClass != null) {
        await widget.onEditClass!(item, values);
        if (!mounted) return;
      }

      await _fetchClasses();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message.isNotEmpty
                ? message
                : 'School class updated successfully.',
          ),
        ),
      );
    } catch (e) {
      debugPrint('_onEditClass error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error updating class.')),
      );
    } finally {
      if (mounted) {
        setState(() => _busyIds.remove(id));
      }
    }
  }

  Future<void> _onDeleteClass(dynamic item, int index) async {
    final String id = _classId(item, index);
    if (_busyIds.contains(id)) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Class'),
          content: Text('Delete "${_className(item)}"?'),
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

    setState(() => _busyIds.add(id));
    try {
      final Map<String, dynamic> response =
      await _adminService.deleteSchoolClass(classId: id);

      if (!mounted) return;

      final dynamic rawSuccess = response['success'];
      final bool deleted = rawSuccess == true ||
          rawSuccess == 1 ||
          rawSuccess?.toString().toLowerCase() == 'true';
      final String message = (response['message'] ?? '').toString().trim();

      if (deleted) {
        if (widget.onDeleteClass != null) {
          await widget.onDeleteClass!(item);
          if (!mounted) return;
        }

        setState(() {
          _classes = List<dynamic>.from(_classes)..removeAt(index);
          if (_classes.isEmpty) {
            _errorMessage = 'No classes found.';
          }
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message.isNotEmpty ? message : 'Class deleted.'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message.isNotEmpty ? message : 'Failed to delete class.',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('_onDeleteClass error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error deleting class.')),
      );
    } finally {
      if (mounted) {
        setState(() => _busyIds.remove(id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text('School Classes',style: TextStyle(fontSize: 15),),
        actions: [
          FilledButton.tonalIcon(
            onPressed: _isLoading ? null : _onAddClass,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add'),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _fetchClasses,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _classes.isEmpty
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _errorMessage ?? 'No classes found.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      )
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _classes.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (BuildContext context, int index) {
          final dynamic item = _classes[index];
          final String id = _classId(item, index);
          final bool isBusy = _busyIds.contains(id);
          final bool isActive = _isActive(item);

          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.cyan.withValues(alpha: 0.14),
                child: const Icon(
                  Icons.class_outlined,
                  color: Colors.cyan,
                ),
              ),
              title: Text(
                _className(item),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(isActive ? 'Active' : 'Inactive'),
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
                    onPressed: () => _onEditClass(item, index),
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    onPressed: () =>
                        _onDeleteClass(item, index),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}