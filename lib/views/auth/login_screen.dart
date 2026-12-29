import 'package:flutter/material.dart';
import 'package:momsonteaching_app/data/model_datas/user_entity.dart';
import 'package:momsonteaching_app/data/services/auth_services.dart';
import 'package:momsonteaching_app/views/parent/parent_shell.dart';
import 'package:momsonteaching_app/views/utilities/utils.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/user_model.dart';
import '../../logic/auth_provider.dart';
import '../../logic/otpscreen.dart';
import '../admin/admin_shell.dart';
import '../superadmin/superadminshell.dart';
import '../teacher/teacher_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  UserRole _selectedRole = UserRole.parent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.school_rounded, size: 56, color: Color(0xFF2B4C7E)),
                    const SizedBox(height: 12),
                    const Text(
                      'Moms On Teaching',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'One-to-One Tuition Portal',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 24),
                    DropdownButtonFormField<UserRole>(
                      value: _selectedRole,
                      decoration: const InputDecoration(
                        labelText: 'Select Role (Demo Access)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      items: const [
                        DropdownMenuItem(value: UserRole.parent, child: Text('Parent / Guardian')),
                        DropdownMenuItem(value: UserRole.teacher, child: Text('Teacher')),
                        DropdownMenuItem(value: UserRole.admin, child: Text('Admin')),
                        DropdownMenuItem(value: UserRole.superAdmin, child: Text('Super Admin')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedRole = val);
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email Address',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // TextField(
                    //   controller: _passwordController,
                    //   obscureText: true,
                    //   decoration: const InputDecoration(
                    //     labelText: 'Password',
                    //     border: OutlineInputBorder(),
                    //     prefixIcon: Icon(Icons.lock_outline),
                    //   ),
                    // ),
                    // Align(
                    //   alignment: Alignment.centerRight,
                    //   child: TextButton(
                    //     onPressed: () {
                    //       ScaffoldMessenger.of(context).showSnackBar(
                    //         const SnackBar(content: Text('Password recovery link sent to registered email.')),
                    //       );
                    //     },
                    //     child: const Text('Forgot Password?'),
                    //   ),
                    // ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () async {
                       // context.read<AuthProvider>().loginAsRole(_selectedRole);

                        if(_emailController.text.trim().isNotEmpty){

                          new Utils().showLoaderDialog(context);

                          UserEntity userentity=await new AuthService().loginAsRole(_selectedRole,_emailController.text.trim());
                          Navigator.pop(context);
                          if(userentity.success)
                            {



                              // final bool? verified = await Navigator.of(context).push<bool>(
                              //   MaterialPageRoute(
                              //     builder: (_) => EmailOtpScreen(
                              //       email: _emailController.text.trim(),
                              //       onVerifyOtp: (otp) async {
                              //         // Call your backend endpoint to validate OTP for email
                              //         // return await authService.verifyEmailOtp(email: draftAdmin.email, otp: otp);
                              //         return otp.length == 6;
                              //       },
                              //       onResendOtp: () async {
                              //         // Call your backend endpoint to resend OTP
                              //         // await authService.sendEmailOtp(email: draftAdmin.email);
                              //       },
                              //     ),
                              //   ),
                              // );

                              final bool? verified = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EmailOtpScreen(
                                    email: _emailController.text.trim(),
                                    smtpConfig: SmtpOtpConfig(
                                      host: 'smtp.gmail.com',
                                      port: 587,
                                      username: 'momsonteaching0.2@gmail.com',
                                      password: 'rxad cbtb bkax tuiz',
                                      fromEmail: 'momsonteaching0.2@gmail.com',
                                    ),
                                  ),
                                ),
                              );

                              if (verified == true && context.mounted) {
                                // Proceed with admin creation

                                final SharedPreferences prefs = await SharedPreferences.getInstance();
                                prefs.setString(Utils.token_key, userentity.data!.token.toString());
                                prefs.setString(Utils.user_type, userentity.data!.user!.userType.toString());

                                prefs.setString(Utils.user_id, userentity.data!.user!.id.toString());
                                prefs.setString(Utils.user_email, userentity.data!.user!.email.toString());
                                if(userentity.data!.user!.userType==1)
                                {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>  SuperAdminDashboardScreen(), // or TeacherShell(), ParentShell(), AdminShell()
                                    ),
                                  );
                                }
                                else if(userentity.data!.user!.userType==2){

                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>  AdminShell(), // or TeacherShell(), ParentShell(), AdminShell()
                                    ),
                                  );
                                }
                                else if(userentity.data!.user!.userType==3){


                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>  TeacherShell(), // or TeacherShell(), ParentShell(), AdminShell()
                                    ),
                                  );

                                }
                                else if(userentity.data!.user!.userType==4){
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>  ParentShell(), // or TeacherShell(), ParentShell(), AdminShell()
                                    ),
                                  );
                                }
                              }
                              }


                          else{
                            new Utils().showAlertDialog(context, "Login failed");

                          }



                        }
                        else{

                          new Utils().showAlertDialog(context, "Enter your email ID");
                        }


                      },
                      child: const Text('Sign In', style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
