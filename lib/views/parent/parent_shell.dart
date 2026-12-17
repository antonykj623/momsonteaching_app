
import 'package:flutter/material.dart';
import 'package:momsonteaching_app/views/parent/parentProfile.dart';
import 'package:momsonteaching_app/views/utilities/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/web/api_helper.dart';
import '../auth/login_screen.dart';
import 'parent_home_screen.dart';
import 'parent_homework_screen.dart';
import 'parent_academics_screen.dart';
import 'parent_fees_screen.dart';
import '../shared/messages_screen.dart';



class ParentShell extends StatefulWidget {
  const ParentShell({super.key});

  @override
  State<ParentShell> createState() => _ParentShellState();
}

class _ParentShellState extends State<ParentShell> {
  final ApiHelper _apiHelper = ApiHelper();

  int _currentIndex = 0;
  bool _isLoadingChildren = true;


  final List<Widget> _screens = [
    ParentHomeScreen(),
    const ParentHomeworkScreen(),
    const ParentAcademicsScreen(),
    const ParentFeesScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadParentChildren();
  }

  Future<void> _loadParentChildren() async {
    // try {
    //   final prefs = await SharedPreferences.getInstance();
    //   final String? rawUser = prefs.getString('auth_user');
    //   String parentId = '';
    //
    //   if (rawUser != null && rawUser.isNotEmpty) {
    //     final Map<String, dynamic> userMap =
    //     jsonDecode(rawUser) as Map<String, dynamic>;
    //     parentId = userMap['id']?.toString() ?? '';
    //   }
    //
    //   // Replace 'students/by-parent' with your actual Laravel endpoint if different
    //   final String responseBody = await _apiHelper.getApiResponse(
    //     'students/by-parent',
    //     queryParams: parentId.isNotEmpty ? {'parent_id': parentId} : null,
    //   );
    //
    //   final Map<String, dynamic> decoded =
    //   jsonDecode(responseBody) as Map<String, dynamic>;
    //   final List<dynamic> rawList =
    //   decoded['data'] is List ? decoded['data'] as List<dynamic> : [];
    //
    //   final List<ChildItem> parsedChildren = rawList
    //       .whereType()
    //       .map(ChildItem.fromJson)
    //       .where((child) => child.id.isNotEmpty)
    //       .toList();
    //
    //   if (!mounted) return;
    //   setState(() {
    //     _children = parsedChildren;
    //     _currentChild = parsedChildren.isNotEmpty ? parsedChildren.first : null;
    //     _isLoadingChildren = false;
    //   });
    // } catch (e) {
    //   debugPrint('Error loading children: $e');
    //   if (!mounted) return;
    //   setState(() {
    //     _isLoadingChildren = false;
    //   });
    // }
  }

  Future<void> _logout() async {
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to log out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !mounted) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(Utils.token_key);
    await prefs.remove(Utils.user_type);
    await prefs.remove(Utils.user_id);

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {


    return Scaffold(
      appBar: AppBar(
        title:  Text('Moms On Teaching',style: TextStyle(fontSize: 15),),
        actions: [

          // IconButton(
          //   icon: const Icon(Icons.chat_bubble_outline),
          //   tooltip: 'Teacher Chat',
          //   onPressed: currentChild == null
          //       ? null
          //       : () {
          //     Navigator.push(
          //       context,
          //       MaterialPageRoute(
          //         builder: (_) => MessagesScreen(
          //           studentId: currentChild.id,
          //           title: 'Chat (${currentChild.name})',
          //         ),
          //       ),
          //     );
          //   },
          // ),

          IconButton(
            icon:  Icon(Icons.person,color: Colors.white,),
            onPressed: (){

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) =>  ParentProfileScreen(), // or TeacherShell(), ParentShell(), AdminShell()
                ),
              );
            },
          ),

          IconButton(
            icon:  Icon(Icons.chat_bubble_outline,color: Colors.white,),
            onPressed: (){


            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.document_scanner_outlined),
            label: 'Homework',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            label: 'Progress & Notes',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            label: 'Fees',
          ),
        ],
      ),
    );
  }
}