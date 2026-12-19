import 'package:flutter/material.dart';
import 'teacher_home_screen.dart';
import 'teacher_calendar_screen.dart';
import 'teacher_attendance_screen.dart';
import 'teacher_homework_screen.dart';
import '../shared/messages_screen.dart';

class TeacherShell extends StatefulWidget {
  final String teacherName;
  final VoidCallback? onLogout;

  const TeacherShell({
    super.key,
    this.teacherName = '',
    this.onLogout,
  });

  @override
  State<TeacherShell> createState() => _TeacherShellState();
}

class _TeacherShellState extends State<TeacherShell> {
  int _currentIndex = 0;

  late final List<Widget> _screens = [
     TeacherHomeScreen(),
     TeacherCalendarScreen(),
     TeacherAttendanceScreen(),
     TeacherHomeworkScreen(),
     TeacherTestsNotesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final titleSuffix = widget.teacherName.trim().isEmpty
        ? 'Teacher'
        : 'Teacher • ${widget.teacherName.trim()}';

    return Scaffold(
      appBar: AppBar(
        title: Text('MOT $titleSuffix',style: TextStyle(fontSize: 14),),
        actions: [
          IconButton(
            icon: const Icon(Icons.note),
            tooltip: 'Parent Messages',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>  TeacherTestsNotesScreen(

                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            tooltip: 'Parent Messages',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MessagesScreen(
                    studentId: 'S-01',
                    title: 'Parent Chat: Aarav Sharma',
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: widget.onLogout ?? () {},
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'Schedule'),
          NavigationDestination(icon: Icon(Icons.fact_check_outlined), label: 'Attendance'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), label: 'Homework'),

        ],
      ),
    );
  }
}

class TeacherTestsNotesScreen extends StatefulWidget {
  const TeacherTestsNotesScreen({super.key});

  @override
  State<TeacherTestsNotesScreen> createState() => _TeacherTestsNotesScreenState();
}

class _TeacherTestsNotesScreenState extends State<TeacherTestsNotesScreen> {
  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      body: Container(),
    );
  }
}