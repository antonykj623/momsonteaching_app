import 'dart:collection';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:momsonteaching_app/data/web/api_helper.dart';
import 'package:momsonteaching_app/views/utilities/apicredentials.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model_datas/user_entity.dart';
import '../models/user_model.dart';



class AuthService {

  AuthService();


  Future<UserEntity> loginAsRole(
      UserRole role,String email) async {
    int userTypeCode=0;

    UserEntity userEntity=new UserEntity();
    switch (role) {
      case UserRole.teacher:
        userTypeCode = 3;
        break;
      case UserRole.parent:
        userTypeCode = 4;
        break;
      case UserRole.admin:
        userTypeCode = 2;
        break;
      case UserRole.superAdmin:
        userTypeCode = 1;
        break;
    }

    Map<String,dynamic>mp=new HashMap();
    mp['username']=email;
    mp['user_type']=userTypeCode.toString();

    try {
      String response = await ApiHelper().postApiResponse(
          ApiMethodeCredentials.baseurl + ApiMethodeCredentials.login, mp);
      userEntity = UserEntity.fromJson(jsonDecode(response));

      return userEntity;
    }
    catch( e,stackTrace)
    {
      return userEntity;
    }

  }



  Future<void> logout() async {


    final SharedPreferences prefs = await SharedPreferences.getInstance();
    // await prefs.remove(tokenKey);
    // await prefs.remove(userKey);
  }
}