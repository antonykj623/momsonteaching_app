import 'package:flutter/material.dart';
import '../data/models/user_model.dart';

class AuthProvider  {
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider();

  // Demo login allowing immediate testing of all 4 roles
  void loginAsRole(UserRole role) {
    switch (role) {
      case UserRole.teacher:

        break;
      case UserRole.parent:

        break;
      case UserRole.admin:

        break;
      case UserRole.superAdmin:

        break;
    }

  }

  void logout() {
    _currentUser = null;

  }
}
