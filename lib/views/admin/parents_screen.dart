import 'package:flutter/material.dart';

import '../../data/services/AdminServices.dart';

class ParentsScreen extends StatefulWidget {
  final AdminService? adminService;

  const ParentsScreen({
    super.key,
    this.adminService,
  });

  @override
  State<ParentsScreen> createState() => _ParentsScreenState();
}

class _ParentsScreenState extends State<ParentsScreen> {
  static const int _parentUserType = 4;

  late final AdminService _adminService;

  bool _isLoading = false;
  String? _errorMessage;
  List _parents = const [];
  String _searchQuery = '';
  final Set<int> _busyParentIds = <int>{};

  @override
  void initState() {
  super.initState();
  _adminService = widget.adminService ?? AdminService();

  WidgetsBinding.instance.addPostFrameCallback((_) {
  if (mounted) {
  _fetchParents();
  }
  });
  }

  bool _isSuccess(dynamic raw) {
  return raw == true ||
  raw == 1 ||
  raw?.toString().toLowerCase() == 'true';
  }

  int _toInt(dynamic raw, {int fallback = 0}) {
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  return int.tryParse((raw ?? '').toString()) ?? fallback;
  }

  List _toMapList(dynamic raw) {
  if (raw is! List) return const [];
  final List list = [];
  for (final item in raw) {
  if (item is Map<String, dynamic>) {
  list.add(item);
  } else if (item is Map) {
  list.add(Map<String, dynamic>.from(item));
  }
  }
  return list;
  }

  Future<void> _fetchParents() async {
  setState(() {
  _isLoading = true;
  _errorMessage = null;
  });

  try {
  final Map<String, dynamic> response =
  await _adminService.getUsersByType(userType: _parentUserType);
  if (!mounted) return;

  final List rows = _toMapList(response['data']);
  final String msg = (response['message'] ?? '').toString().trim();

  setState(() {
  _parents = rows;
  _isLoading = false;
  if (rows.isEmpty) {
  _errorMessage = msg.isNotEmpty ? msg : 'No parents found.';
  }
  });
  } catch (e) {
  debugPrint('_fetchParents error: $e');
  if (!mounted) return;
  setState(() {
  _parents = const [];
  _isLoading = false;
  _errorMessage = 'Failed to load parents.';
  });
  }
  }

  List get _filteredParents {
  final String q = _searchQuery.trim().toLowerCase();
  if (q.isEmpty) return _parents;
  return _parents.where((p) {
  final String name = (p['name'] ?? '').toString().toLowerCase();
  final String email = (p['email'] ?? '').toString().toLowerCase();
  final String mobile = (p['mobile'] ?? '').toString().toLowerCase();
  return name.contains(q) || email.contains(q) || mobile.contains(q);
  }).toList();
  }

  Future<void> _onAddParent() async {
  final Map<String, dynamic>? values = await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => const _ParentFormDialog(title: 'Add Parent'),
  );
  if (values == null || !mounted) return;

  setState(() => _isLoading = true);
  try {
  final Map<String, dynamic> response = await _adminService.addUser(
  name: values['name'].toString(),
  email: values['email'].toString(),
  mobile: values['mobile'].toString(),
  userType: _parentUserType,
  password: values['password']?.toString(),
  );
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  await _fetchParents();
  if (!mounted) return;
  _showSnack(msg.isNotEmpty ? msg : 'Parent added successfully.');
  } else {
  setState(() => _isLoading = false);
  _showSnack(msg.isNotEmpty ? msg : 'Failed to add parent.');
  }
  } catch (e) {
  debugPrint('_onAddParent error: $e');
  if (!mounted) return;
  setState(() => _isLoading = false);
  _showSnack('Error adding parent.');
  }
  }

  Future<void> _onEditParent(Map<String, dynamic> parent) async {
  final int id = _toInt(parent['id']);
  if (id <= 0 || _busyParentIds.contains(id)) return;

  final Map<String, dynamic>? values = await showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => _ParentFormDialog(
  title: 'Edit Parent',
  initialName: (parent['name'] ?? '').toString(),
  initialEmail: (parent['email'] ?? '').toString(),
  initialMobile: (parent['mobile'] ?? '').toString(),
  isEditing: true,
  ),
  );
  if (values == null || !mounted) return;

  setState(() => _busyParentIds.add(id));
  try {
  final Map<String, dynamic> response = await _adminService.updateUser(
  id: id,
  name: values['name'].toString(),
  email: values['email'].toString(),
  mobile: values['mobile'].toString(),
  userType: _parentUserType,
  password: values['password']?.toString(),
  );
  if (!mounted) return;

  final bool ok = _isSuccess(response['success']);
  final String msg = (response['message'] ?? '').toString().trim();
  if (ok) {
  await _fetchParents();
  if (!mounted) return;
  _showSnack(msg.isNotEmpty ? msg : 'Parent updated successfully.');
  } else {
  _showSnack(msg.isNotEmpty ? msg : 'Failed to update parent.');
  }
  } catch (e) {
  debugPrint('_onEditParent error: $e');
  if (mounted) _showSnack('Error updating parent.');
  } finally {
  if (mounted) setState(() => _busyParentIds.remove(id));
  }
  }

  Future<void> _onDeleteParent(Map<String, dynamic> parent) async {
  final int id = _toInt(parent['id']);
  if (id <= 0 || _busyParentIds.contains(id)) return;

  final String name = (parent['name'] ?? 'Parent').toString();
  final bool? confirmed = await showDialog<bool>(
  context: context,
  builder: (ctx) => AlertDialog(
  title: const Text('Delete Parent'),
  content: Text('Delete "$name"?'),
  actions: [
  TextButton(
  onPressed: () => Navigator.of(ctx).pop(false),
  child: const Text('Cancel'),
  ),
  FilledButton(
  style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
  onPressed: () => Navigator.of(ctx).pop(true),
  child: const Text('Delete'),
  ),
  ],
  ),
  );
  if (confirmed != true || !mounted) return;

  setState(() => _busyParentIds.add(id));
  try {
  final Map<String, dynamic> response =
  await _adminService.deleteUser(userId: id);
  if (!mounted) return;

  if (_isSuccess(response['success'])) {
  setState(() {
  _parents = _parents.where((p) => _toInt(p['id']) != id).toList();
  if (_parents.isEmpty) {
  _errorMessage = 'No parents found.';
  }
  });
  _showSnack('Parent deleted successfully.');
  } else {
  final String msg = (response['message'] ?? '').toString().trim();
  _showSnack(msg.isNotEmpty ? msg : 'Failed to delete parent.');
  }
  } catch (e) {
  debugPrint('_onDeleteParent error: $e');
  if (mounted) _showSnack('Error deleting parent.');
  } finally {
  if (mounted) setState(() => _busyParentIds.remove(id));
  }
  }

  void _showSnack(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text(message)),
  );
  }

  @override
  Widget build(BuildContext context) {
  final List visibleParents = _filteredParents;

  return Scaffold(
  appBar: AppBar(
  title: const Text('Parents'),
  actions: [
  FilledButton.tonalIcon(
  onPressed: _isLoading ? null : _onAddParent,
  icon: const Icon(Icons.person_add_alt_1, size: 18),
  label: const Text('Add'),
  ),
  const SizedBox(width: 4),
  IconButton(
  tooltip: 'Refresh',
  onPressed: _isLoading ? null : _fetchParents,
  icon: const Icon(Icons.refresh),
  ),
  ],
  ),
  body: Column(
  children: [
  Padding(
  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
  child: TextField(
  decoration: const InputDecoration(
  hintText: 'Search parent by name, email, or mobile',
  prefixIcon: Icon(Icons.search),
  border: OutlineInputBorder(),
  isDense: true,
  ),
  onChanged: (value) => setState(() => _searchQuery = value),
  ),
  ),
  Expanded(
  child: _isLoading
  ? const Center(child: CircularProgressIndicator())
      : visibleParents.isEmpty
  ? Center(
  child: Padding(
  padding: const EdgeInsets.all(24),
  child: Text(
  _errorMessage ?? 'No parents found.',
  textAlign: TextAlign.center,
  style: const TextStyle(color: Colors.grey),
  ),
  ),
  )
      : ListView.separated(
  padding: const EdgeInsets.all(16),
  itemCount: visibleParents.length,
  separatorBuilder: (_, __) => const SizedBox(height: 8),
  itemBuilder: (context, index) {
  final parent = visibleParents[index];
  final int id = _toInt(parent['id']);
  final bool isBusy = _busyParentIds.contains(id);
  final String name =
  (parent['name'] ?? 'Unnamed Parent').toString();
  final String initial = name.trim().isNotEmpty
  ? name.trim()[0].toUpperCase()
      : 'P';

  return Card(
  child: ListTile(
  leading: CircleAvatar(
  backgroundColor:
  Colors.teal.withValues(alpha: 0.14),
  child: Text(
  initial,
  style: const TextStyle(
  color: Colors.teal,
  fontWeight: FontWeight.bold,
  ),
  ),
  ),
  title: Text(
  name,
  style: const TextStyle(
  fontWeight: FontWeight.w600,
  ),
  ),
  subtitle: Text(
  '${parent['email'] ?? ''} • ${parent['mobile'] ?? ''}',
  ),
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
  onPressed: () => _onEditParent(parent),
  ),
  IconButton(
  tooltip: 'Delete',
  icon: const Icon(
  Icons.delete_outline,
  color: Colors.redAccent,
  ),
  onPressed: () =>
  _onDeleteParent(parent),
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

class _ParentFormDialog extends StatefulWidget {
  final String title;
  final String initialName;
  final String initialEmail;
  final String initialMobile;
  final bool isEditing;

  const _ParentFormDialog({
    required this.title,
    this.initialName = '',
    this.initialEmail = '',
    this.initialMobile = '',
    this.isEditing = false,
  });

  @override
  State<_ParentFormDialog> createState() => _ParentFormDialogState();
}

class _ParentFormDialogState extends State<_ParentFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _mobileController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _emailController = TextEditingController(text: widget.initialEmail);
    _mobileController = TextEditingController(text: widget.initialMobile);
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop({
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'mobile': _mobileController.text.trim(),
      'password': _passwordController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Enter name' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final text = (v ?? '').trim();
                  if (text.isEmpty || !text.contains('@')) {
                    return 'Enter valid email';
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
                ),
                validator: (v) => (v == null || v.trim().length < 7)
                    ? 'Enter valid mobile'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: widget.isEditing
                      ? 'New Password (optional)'
                      : 'Password',
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  if (!widget.isEditing && (v ?? '').trim().isEmpty) {
                    return 'Enter password';
                  }
                  return null;
                },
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
          child: const Text('Save'),
        ),
      ],
    );
  }
}