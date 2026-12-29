import 'package:flutter/material.dart';
import 'package:momsonteaching_app/views/admin/marklistadmin.dart';
import 'package:momsonteaching_app/views/admin/parents_screen.dart';
import 'package:momsonteaching_app/views/admin/schoolclass.dart';
import 'package:momsonteaching_app/views/admin/schooldivision.dart';
import 'package:momsonteaching_app/views/admin/students_screen.dart';
import 'package:momsonteaching_app/views/admin/subject_screen.dart';
import 'package:momsonteaching_app/views/admin/teachers_screen.dart';
import 'package:momsonteaching_app/views/auth/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'adminattendance.dart';
import 'exams.dart';
import 'fee_collection.dart';

enum AdminMenuSection {
  teachers,
  parents,
  students,
  subjects,
  marks,
  exams,
  feeCollection,
  classes,
  divisions,
  attendance,
}

class AdminMenuItem {
  final AdminMenuSection section;
  final String label;
  final IconData icon;
  final Color color;

  const AdminMenuItem({
    required this.section,
    required this.label,
    required this.icon,
    required this.color,
  });
}

class AdminStudentRecord {
  final String id;
  final String name;
  final String gradeClass;
  final double feeDue;

  const AdminStudentRecord({
    required this.id,
    required this.name,
    required this.gradeClass,
    required this.feeDue,
  });

  AdminStudentRecord copyWith({
    String? id,
    String? name,
    String? gradeClass,
    double? feeDue,
  }) {
    return AdminStudentRecord(
      id: id ?? this.id,
      name: name ?? this.name,
      gradeClass: gradeClass ?? this.gradeClass,
      feeDue: feeDue ?? this.feeDue,
    );
  }
}

class AdminSessionRecord {
  final String id;
  final String title;

  const AdminSessionRecord({
    required this.id,
    required this.title,
  });
}

class AdminShell extends StatefulWidget {
  final List<AdminStudentRecord> initialStudents;
  final List<AdminSessionRecord> initialSessions;
  final Future<void> Function()? onLogout;
  final Future<bool> Function(String studentId, double newFeeDue)?
  onUpdateStudentFeeDue;
  final void Function(AdminMenuSection section)? onMenuSelected;

  const AdminShell({
    super.key,
    this.initialStudents = const [],
    this.initialSessions = const [],
    this.onLogout,
    this.onUpdateStudentFeeDue,
    this.onMenuSelected,
  });

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  static const List<AdminMenuItem> _menuItems = [
    AdminMenuItem(
      section: AdminMenuSection.teachers,
      label: 'Teachers',
      icon: Icons.person_outline,
      color: Colors.indigo,
    ),
    AdminMenuItem(
      section: AdminMenuSection.parents,
      label: 'Parents',
      icon: Icons.family_restroom,
      color: Colors.purple,
    ),
    AdminMenuItem(
      section: AdminMenuSection.students,
      label: 'Students',
      icon: Icons.school_outlined,
      color: Colors.blue,
    ),
    AdminMenuItem(
      section: AdminMenuSection.subjects,
      label: 'Subjects',
      icon: Icons.menu_book_outlined,
      color: Colors.deepOrange,
    ),
    AdminMenuItem(
      section: AdminMenuSection.marks,
      label: 'Marks',
      icon: Icons.grade_outlined,
      color: Colors.amber,
    ),
    AdminMenuItem(
      section: AdminMenuSection.exams,
      label: 'Exams',
      icon: Icons.assignment_outlined,
      color: Colors.redAccent,
    ),
    AdminMenuItem(
      section: AdminMenuSection.feeCollection,
      label: 'Fee collection',
      icon: Icons.payments_outlined,
      color: Colors.teal,
    ),
    AdminMenuItem(
      section: AdminMenuSection.classes,
      label: 'Classes',
      icon: Icons.class_outlined,
      color: Colors.cyan,
    ),
    AdminMenuItem(
      section: AdminMenuSection.divisions,
      label: 'Divisions',
      icon: Icons.account_tree_outlined,
      color: Colors.brown,
    ),
    AdminMenuItem(
      section: AdminMenuSection.attendance,
      label: 'Attendance',
      icon: Icons.fact_check_outlined,
      color: Colors.green,
    ),
  ];

  late List<AdminStudentRecord> _students;
  late List<AdminSessionRecord> _sessions;
  AdminMenuSection? _selectedMenu;
  final Set<String> _updatingStudentIds = <String>{};
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _students = List<AdminStudentRecord>.from(widget.initialStudents);
    _sessions = List<AdminSessionRecord>.from(widget.initialSessions);
  }



  void _handleMenuTap(AdminMenuItem item) {
    setState(() => _selectedMenu = item.section);

    if (widget.onMenuSelected != null) {
      widget.onMenuSelected!(item.section);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Selected ${item.label}')),
    );

    if(item.label=="Exams")
      {

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ExamsScreen(

            ),
          ),
        );


      }

    if(item.label=="Classes")
    {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SchoolClassesScreen(

          ),
        ),
      );
    }

    if(item.label=="Divisions")
      {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) =>  DivisionsScreen()),
        );
      }

    if(item.label=="Attendance")
    {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) =>  AttendanceListScreenAdmin()),
      );
    }
    if(item.label=="Teachers")
    {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) =>  TeachersScreen()),
      );
    }
    if(item.label=="Parents")
    {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) =>  ParentsScreen()),
      );
    }
    if(item.label=="Students")
    {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) =>  StudentsScreen()),
      );
    }

    if(item.label=="Marks")
    {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) =>  MarkListScreen()),
      );
    }

    if(item.label=="Subjects")
    {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) =>  SubjectsScreen()),
      );
    }

    if(item.label=="Fee collection")
    {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) =>  FeeCollectionScreen()),
      );
    }



  }

  Future<void> _toggleStudentFee(AdminStudentRecord student) async {
    if (_updatingStudentIds.contains(student.id)) return;

    final double nextFeeDue = student.feeDue == 0 ? 3500 : 0;

    setState(() => _updatingStudentIds.add(student.id));
    try {
      bool persisted = true;
      if (widget.onUpdateStudentFeeDue != null) {
        persisted =
        await widget.onUpdateStudentFeeDue!(student.id, nextFeeDue);
      }

      if (!mounted || !persisted) return;

      setState(() {
        _students = _students.map((item) {
          if (item.id != student.id) return item;
          return item.copyWith(feeDue: nextFeeDue);
        }).toList();
      });
    } finally {
      if (mounted) {
        setState(() => _updatingStudentIds.remove(student.id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text('MOT Admin & Operations',style: TextStyle(fontSize: 16),),
        actions: [
          IconButton(
            onPressed: () async {
              final bool? confirmed = await showDialog<bool>(
                context: context,
                builder: (BuildContext dialogContext) {
                  return AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                        ),
                        child: const Text('Logout'),
                      ),
                    ],
                  );
                },
              );

              if (confirmed != true) return;

              final SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.clear();

              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) =>  LoginScreen()), // replace with your login widget
                    (route) => false,
              );
            },
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Operational Overview',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          '${_students.length}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text('Active Students'),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          '${_sessions.length}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text('Scheduled Sessions'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Admin Menus',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _menuItems.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.3,
            ),
            itemBuilder: (BuildContext context, int index) {
              final AdminMenuItem item = _menuItems[index];
              final bool isSelected = _selectedMenu == item.section;

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: isSelected
                      ? BorderSide(color: item.color, width: 1.5)
                      : BorderSide.none,
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _handleMenuTap(item),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: item.color.withValues(alpha: 0.14),
                          child: Icon(item.icon, color: item.color, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}