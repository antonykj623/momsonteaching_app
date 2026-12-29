import 'package:flutter/material.dart';


import '../../data/admin_model/add_class_response_entity.dart';
import '../../data/admin_model/class_models_entity.dart';
import '../../data/services/AdminServices.dart';


class AddClassDialog extends StatefulWidget {
  final AdminService? adminService;

  const AddClassDialog({
    super.key,
    this.adminService,
  });

  @override
  State<AddClassDialog> createState() => _AddClassDialogState();
}

class _AddClassDialogState extends State<AddClassDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  late final AdminService _adminService;

  bool _isActive = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _adminService = widget.adminService ?? AdminService();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final AddClassResponseEntity response = await _adminService.addSchoolClass(
        name: _nameController.text.trim(),
        status: _isActive ? 1 : 0,
      );

      if (!mounted) return;

      final bool isSuccess = response.success == true;
      if (isSuccess) {
        Navigator.of(context).pop(response);
      } else {
        setState(() {
          _isSubmitting = false;
          _errorMessage = (response.message ?? '').trim().isNotEmpty
              ? response.message!.trim()
              : 'Failed to add class.';
        });
      }
    } catch (e) {
      debugPrint('AddClassDialog _submit error: $e');
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = 'Error adding class. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Class'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              enabled: !_isSubmitting,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Class Name',
                hintText: 'e.g. 9th',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter class name';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Active'),
              value: _isActive,
              onChanged: _isSubmitting
                  ? null
                  : (bool value) => setState(() => _isActive = value),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 6),
              Text(
                _errorMessage!,
                style: const TextStyle(fontSize: 12, color: Colors.redAccent),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Text('Submit'),
        ),
      ],
    );
  }
}