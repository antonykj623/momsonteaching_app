import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:momsonteaching_app/data/admin_model/class_models_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../views/utilities/apicredentials.dart';
import '../../views/utilities/utils.dart';
import '../admin_model/add_class_response_entity.dart';
import '../model_datas/examlist_entity.dart';
import '../super_admin_model/admin_create_response_entity.dart';
import '../web/api_helper.dart';

class AdminService{

  AdminService();

  Future<ExamlistEntity> getExamLinksByStudent(String year
      ) async {


    ExamlistEntity studentEntity=new ExamlistEntity();
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    String date_conduct=Utils().getCurrentDateYmd();

    try {
      String response = await ApiHelper().getApiResponse(
          ApiMethodeCredentials.baseurl + ApiMethodeCredentials.examlist+"?year="+year);



      studentEntity = ExamlistEntity.fromJson(jsonDecode(response));



      return studentEntity;
    }
    catch( e,stackTrace)
    {
      return studentEntity;
    }

  }


  Future<ClassModelsEntity> getSchoolClasses() async {
    ClassModelsEntity classEntity = ClassModelsEntity();

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String token = prefs.getString('token') ?? '';

      final String url =
          '${ApiMethodeCredentials.baseurl}${ApiMethodeCredentials.schoolclass}';

      final String response = await ApiHelper().getApiResponse(
        url,

      );

      classEntity = ClassModelsEntity.fromJson(jsonDecode(response));
      return classEntity;
    } catch (e, stackTrace) {
      debugPrint('getSchoolClasses error: $e');
      debugPrint('$stackTrace');
      return classEntity;
    }
  }

  Future<AddClassResponseEntity> addSchoolClass({
    required String name,
    int status = 1,
  }) async {
    AddClassResponseEntity responseEntity = AddClassResponseEntity();

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String token = prefs.getString('token') ?? '';

       String url =
          '${ApiMethodeCredentials.baseurl}${ApiMethodeCredentials.addClass}';

      final String response = await ApiHelper().postApiResponse(
        url,
         {
          'name': name.trim(),
          'status': status.toString(),
        }

      );

      responseEntity = AddClassResponseEntity.fromJson(jsonDecode(response));
      return responseEntity;
    } catch (e, stackTrace) {
      debugPrint('addSchoolClass error: $e');
      debugPrint('$stackTrace');
      return responseEntity;
    }
  }

  Future deleteSchoolClass({
    required String classId,
  }) async {
    final String trimmedId = classId.trim();
    if (trimmedId.isEmpty) {
      return {
        'success': false,
        'message': 'Invalid class ID.',
      };
    }

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String token = prefs.getString('token') ?? '';

      final String url =
          '${ApiMethodeCredentials.baseurl}${ApiMethodeCredentials.deleteClass}/${Uri.encodeComponent(trimmedId)}';

      final String response = await ApiHelper().deleteApiResponse(
        url
      );

      final dynamic decoded = jsonDecode(response);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }

      return {
        'success': false,
        'message': 'Unexpected response format.',
      };
    } catch (e, stackTrace) {
      debugPrint('deleteSchoolClass error: $e');
      debugPrint('$stackTrace');
      return {
        'success': false,
        'message': 'Failed to delete school class.',
        'error': e.toString(),
      };
    }
  }

  Future<AddClassResponseEntity> updateSchoolClass({
    required String classId,
    required String name,
    int status = 1,
  }) async {
    AddClassResponseEntity responseEntity = AddClassResponseEntity();

    final String trimmedId = classId.trim();
    if (trimmedId.isEmpty) {
      return responseEntity;
    }

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String token = prefs.getString('token') ?? '';

      final String url =
          '${ApiMethodeCredentials.baseurl}${ApiMethodeCredentials.updateClass}/${Uri.encodeComponent(trimmedId)}';

      final String response = await ApiHelper().putApiResponse(
        url,
         {
          'name': name,
          'status': status,
        }
      );

      responseEntity = AddClassResponseEntity.fromJson(jsonDecode(response));
      return responseEntity;
    } catch (e, stackTrace) {
      debugPrint('updateSchoolClass error: $e');
      debugPrint('$stackTrace');
      return responseEntity;
    }
  }

}