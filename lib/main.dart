import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:momsonteaching_app/views/superadmin/superadminshell.dart';
import 'package:momsonteaching_app/views/utilities/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/app_theme.dart';
import 'views/auth/login_screen.dart';
import 'views/teacher/teacher_shell.dart';
import 'views/parent/parent_shell.dart';
import 'views/admin/admin_shell.dart';
import 'data/models/user_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MomsOnTeachingApp());
}

class MomsOnTeachingApp extends StatelessWidget {
  const MomsOnTeachingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Moms On Teaching',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});





  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<UserModel?> _sessionFuture;

  @override
  void initState() {
    super.initState();
     _loadSavedUser();
  }

  void _loadSavedUser() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    
    
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString(Utils.token_key);
    final String? user_type = prefs.getString(Utils.user_type);

    if(token!=null)
      {

        if(user_type.toString().compareTo("1")==0)
          {

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) =>  SuperAdminDashboardScreen(), // or TeacherShell(), ParentShell(), AdminShell()
              ),
            );
          }
        else if(user_type.toString().compareTo("2")==0)
          {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) =>  AdminShell(), // or TeacherShell(), ParentShell(), AdminShell()
              ),
            );
          }
        else if(user_type.toString().compareTo("3")==0)
        {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>  TeacherShell(), // or TeacherShell(), ParentShell(), AdminShell()
            ),
          );
        }
        else if(user_type.toString().compareTo("4")==0)
        {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>  ParentShell(), // or TeacherShell(), ParentShell(), AdminShell()
            ),
          );
        }


      }
    else{

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>  LoginScreen(), // or TeacherShell(), ParentShell(), AdminShell()
        ),
      );
    }


  }



  UserRole _mapUserTypeToRole(int userType) {
    switch (userType) {
      case 1:
        return UserRole.admin;
      case 2:
        return UserRole.teacher;
      case 3:
        return UserRole.parent;
      case 4:
        return UserRole.superAdmin;
      default:
        return UserRole.teacher;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.white,
        child: Container(
          width: double.infinity,
          height: double.infinity,

          child: Image.asset("assets/logo.png",width: 150,height: 150, fit: BoxFit.contain,),


        ),

      ),


    );
  }
}