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

  Future<Map<String, dynamic>> getDivisions() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String token = prefs.getString('token') ?? '';

      final String url = '${ApiMethodeCredentials.baseurl}divisions/list';
      final String response = await ApiHelper().getApiResponse(url);

      final dynamic decoded = jsonDecode(response);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);

      return {'success': false, 'message': 'Unexpected response format.'};
    } catch (e, stackTrace) {
      debugPrint('getDivisions error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to fetch divisions.'};
    }
  }

  Future<Map<String, dynamic>> addDivision({
    required String name,
    required int classId,
    int status = 1,
  }) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String token = prefs.getString('token') ?? '';

      final String url = '${ApiMethodeCredentials.baseurl}divisions/add';
      final String response = await ApiHelper().postApiResponse(
        url,
        {
          'name': name.trim(),
          'class_id': classId,
          'status': status,
        },
      );

      final dynamic decoded = jsonDecode(response);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);

      return {'success': false, 'message': 'Unexpected response format.'};
    } catch (e, stackTrace) {
      debugPrint('addDivision error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to add division.'};
    }
  }

  Future<Map<String, dynamic>> updateDivision({
    required String divisionId,
    required String name,
    required int classId,
    int status = 1,
  }) async {
    try {
      final String trimmedId = divisionId.trim();
      if (trimmedId.isEmpty) {
        return {'success': false, 'message': 'Invalid division ID.'};
      }

      final String url =
          '${ApiMethodeCredentials.baseurl}divisions/update/${Uri.encodeComponent(trimmedId)}';

      final String response = await ApiHelper().putApiResponse(
        url,
       {
          'name': name.trim(),
          'class_id': classId,
          'status': status,
        },

      );

      final dynamic decoded = jsonDecode(response);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);

      return {'success': false, 'message': 'Unexpected response format.'};
    } catch (e, stackTrace) {
      debugPrint('updateDivision error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to update division.'};
    }
  }

  Future <dynamic> deleteDivision({
    required String divisionId,
  }) async {
    try {
      final String trimmedId = divisionId.trim();
      if (trimmedId.isEmpty) {
        return {'success': false, 'message': 'Invalid division ID.'};
      }

      final String url =
          '${ApiMethodeCredentials.baseurl}divisions/delete/${Uri.encodeComponent(trimmedId)}';

      final String response = await ApiHelper().deleteApiResponse(url);

      final dynamic decoded = jsonDecode(response);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);

      return {'success': false, 'message': 'Unexpected response format.'};
    } catch (e, stackTrace) {
      debugPrint('deleteDivision error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to delete division.'};
    }
  }


  Future getAttendanceList({
    required int classId,
    required int divisionId,
    required String createdAt,
  }) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String token = prefs.getString('token') ?? '';

      final Uri uri = Uri.parse('${ApiMethodeCredentials.baseurl}attendance/list')
          .replace(
        queryParameters: {
          'class_id': classId.toString(),
          'division_id': divisionId.toString(),
          'create_at': createdAt.trim(),
        },
      );

      final String response = await ApiHelper().getApiResponse(uri.toString());

      final dynamic decoded = jsonDecode(response);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);

      return {'success': false, 'message': 'Unexpected response format.'};
    } catch (e, stackTrace) {
      debugPrint('getAttendanceList error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to load attendance.'};
    }
  }


  Future getUsersByType({required int userType}) async {
    try {
      final String url =
          '${ApiMethodeCredentials.baseurl}user/getUserbyType/$userType';
      final String response = await ApiHelper().getApiResponse(url);
      return _decodeMapResponse(response, fallbackError: 'Failed to load users.');
    } catch (e, stackTrace) {
      debugPrint('getUsersByType error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to load users.'};
    }
  }

  Future addUser({
    required String name,
    required String email,
    required String mobile,
    required int userType,
    String? password,
  }) async {
    try {
      final String url = '${ApiMethodeCredentials.baseurl}user/addUser';
      final Map<String, dynamic> payload = {
        'name': name.trim(),
        'email': email.trim(),
        'mobile': mobile.trim(),
        'user_type': userType.toString(),
        if (password != null && password.trim().isNotEmpty)
          'password': password.trim(),
      };
      final String response = await ApiHelper().postApiResponse(url, payload);
      return _decodeMapResponse(response, fallbackError: 'Failed to add user.');
    } catch (e, stackTrace) {
      debugPrint('addUser error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to add user.'};
    }
  }

  Future updateUser({
    required int id,
    required String name,
    required String email,
    required String mobile,
    required int userType,
    String? password,
  }) async {
    try {
      final String url = '${ApiMethodeCredentials.baseurl}user/updateUser';
      final Map<String, dynamic> payload = {
        'id': id,
        'name': name.trim(),
        'email': email.trim(),
        'mobile': mobile.trim(),
        'user_type': userType.toString(),
        if (password != null && password.trim().isNotEmpty)
          'password': password.trim(),
      };
      final String response = await ApiHelper().postApiResponse(url, payload);
      return _decodeMapResponse(response, fallbackError: 'Failed to update user.');
    } catch (e, stackTrace) {
      debugPrint('updateUser error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to update user.'};
    }
  }

  Future deleteUser({required int userId}) async {
    try {
      final String url = '${ApiMethodeCredentials.baseurl}user/deleteUser/$userId';
      final String response = await ApiHelper().postApiResponse(url,{});
      return _decodeMapResponse(response, fallbackError: 'Failed to delete user.');
    } catch (e, stackTrace) {
      debugPrint('deleteUser error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to delete user.'};
    }
  }

  Future getTeacherClassAssignments({
    int? teacherId,
    int? classId,
    int? divisionId,
    int? status,
  }) async {
    try {
      final Map<String, String> query = {
        if (teacherId != null) 'teacher_id': teacherId.toString(),
        if (classId != null) 'class_id': classId.toString(),
        if (divisionId != null) 'division_id': divisionId.toString(),
        if (status != null) 'status': status.toString(),
      };
      final Uri uri = Uri.parse(
        '${ApiMethodeCredentials.baseurl}teacher-class-assigned/list',
      ).replace(queryParameters: query.isEmpty ? null : query);

      final String response = await ApiHelper().getApiResponse(uri.toString());
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to load teacher assignments.',
      );
    } catch (e, stackTrace) {
      debugPrint('getTeacherClassAssignments error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to load teacher assignments.'};
    }
  }

  Future addTeacherClassAssignment({
    required int teacherId,
    required int classId,
    required int divisionId,
    int status = 1,
  }) async {
    try {
      final String url =
          '${ApiMethodeCredentials.baseurl}teacher-class-assigned/add';
      final String response = await ApiHelper().postApiResponse(
        url,
        {
          'teacher_id': teacherId,
          'class_id': classId,
          'division_id': divisionId,
          'status': status,
        },
      );
      return _decodeMapResponse(response, fallbackError: 'Failed to assign class.');
    } catch (e, stackTrace) {
      debugPrint('addTeacherClassAssignment error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to assign class.'};
    }
  }

  Future updateTeacherClassAssignment({
    required int assignmentId,
    required int teacherId,
    required int classId,
    required int divisionId,
    int status = 1,
  }) async {
    try {
      final String url =
          '${ApiMethodeCredentials.baseurl}teacher-class-assigned/update/$assignmentId';
      final String response = await ApiHelper().putApiResponse(
        url,
        {
          'teacher_id': teacherId,
          'class_id': classId,
          'division_id': divisionId,
          'status': status,
        },
      );
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to update assignment.',
      );
    } catch (e, stackTrace) {
      debugPrint('updateTeacherClassAssignment error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to update assignment.'};
    }
  }

  Future deleteTeacherClassAssignment({
    required int assignmentId,
  }) async {
    try {
      final String url =
          '${ApiMethodeCredentials.baseurl}teacher-class-assigned/delete/$assignmentId';
      final String response = await ApiHelper().deleteApiResponse(url);
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to remove assignment.',
      );
    } catch (e, stackTrace) {
      debugPrint('deleteTeacherClassAssignment error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to remove assignment.'};
    }
  }

  Map<String, dynamic> _decodeMapResponse(
      String response, {
        required String fallbackError,
      }) {
    final dynamic decoded = jsonDecode(response);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
    return {'success': false, 'message': fallbackError};
  }

  Future getStudents({
    int? classId,
    int? divisionId,
    int? parentId,
  }) async {
    try {
      final Map<String, String> query = {
        if (classId != null) 'class': classId.toString(),
        if (divisionId != null) 'division': divisionId.toString(),
        if (parentId != null) 'parent_id': parentId.toString(),
      };
      final Uri uri = Uri.parse('${ApiMethodeCredentials.baseurl}students/list')
          .replace(queryParameters: query.isEmpty ? null : query);

      final String response = await ApiHelper().getApiResponse(uri.toString());
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to load students.',
      );
    } catch (e, stackTrace) {
      debugPrint('getStudents error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to load students.'};
    }
  }

  Future addStudent({
    required String name,
    required int classId,
    required int divisionId,
    required int parentId,
    int status = 1,
  }) async {
    try {
      final String url = '${ApiMethodeCredentials.baseurl}students/add';
      final String response = await ApiHelper().postApiResponse(
        url,
        {
          'name': name.trim(),
          'class': classId,
          'division': divisionId,
          'parent_id': parentId,
          'status': status,
        },
      );
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to add student.',
      );
    } catch (e, stackTrace) {
      debugPrint('addStudent error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to add student.'};
    }
  }

  Future updateStudent({
    required int studentId,
    required String name,
    required int classId,
    required int divisionId,
    required int parentId,
    int status = 1,
  }) async {
    try {
      final String url =
          '${ApiMethodeCredentials.baseurl}students/update/$studentId';
      final String response = await ApiHelper().putApiResponse(
        url,
        {
          'name': name.trim(),
          'class': classId,
          'division': divisionId,
          'parent_id': parentId,
          'status': status,
        },
       
      );
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to update student.',
      );
    } catch (e, stackTrace) {
      debugPrint('updateStudent error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to update student.'};
    }
  }

  Future deleteStudent({required int studentId}) async {
    try {
      final String url =
          '${ApiMethodeCredentials.baseurl}students/delete/$studentId';
      final String response = await ApiHelper().deleteApiResponse(url);
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to delete student.',
      );
    } catch (e, stackTrace) {
      debugPrint('deleteStudent error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to delete student.'};
    }
  }

  Future getExams({
    int? classId,
    int? divisionId,
    int? studentId,
    int? teacherId,
    int? subjectId,
    String? conductDate,
  }) async {
    try {
      final Map<String, String> query = {
        if (classId != null) 'class_id': classId.toString(),
        if (divisionId != null) 'division_id': divisionId.toString(),
        if (studentId != null) 'student_id': studentId.toString(),
        if (teacherId != null) 'teacher_id': teacherId.toString(),
        if (subjectId != null) 'subject_id': subjectId.toString(),
        if (conductDate != null && conductDate.trim().isNotEmpty)
          'conduct_date': conductDate.trim(),
      };

      final Uri uri = Uri.parse('${ApiMethodeCredentials.baseurl}exams/list')
          .replace(queryParameters: query.isEmpty ? null : query);

      final String response = await ApiHelper().getApiResponse(uri.toString());
      return _decodeMapResponse(response, fallbackError: 'Failed to load exams.');
    } catch (e, stackTrace) {
      debugPrint('getExams error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to load exams.'};
    }
  }

  Future addExam({
    required String name,
    required String description,
    required int classId,
    required int divisionId,
    required int studentId,
    required int teacherId,
    required int totalMark,
    required int subjectId,
    required String conductDate,
  }) async {
    try {
      final String url = '${ApiMethodeCredentials.baseurl}exams/add';
      final String response = await ApiHelper().postApiResponse(
        url,
        {
          'name': name.trim(),
          'description': description.trim(),
          'class_id': classId,
          'division_id': divisionId,
          'student_id': studentId,
          'teacher_id': teacherId,
          'total_mark': totalMark,
          'subject_id': subjectId,
          'conduct_date': conductDate.trim(),
        },
      );
      return _decodeMapResponse(response, fallbackError: 'Failed to add exam.');
    } catch (e, stackTrace) {
      debugPrint('addExam error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to add exam.'};
    }
  }

  Future updateExam({
    required int examId,
    required String name,
    required String description,
    required int classId,
    required int divisionId,
    required int studentId,
    required int teacherId,
    required int totalMark,
    required int subjectId,
    required String conductDate,
  }) async {
    try {
      final String url = '${ApiMethodeCredentials.baseurl}exams/update/$examId';
      final String response = await ApiHelper().putApiResponse(
        url,
       {
          'name': name.trim(),
          'description': description.trim(),
          'class_id': classId,
          'division_id': divisionId,
          'student_id': studentId,
          'teacher_id': teacherId,
          'total_mark': totalMark,
          'subject_id': subjectId,
          'conduct_date': conductDate.trim(),
        }

      );
      return _decodeMapResponse(response, fallbackError: 'Failed to update exam.');
    } catch (e, stackTrace) {
      debugPrint('updateExam error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to update exam.'};
    }
  }

  Future deleteExam({required int examId}) async {
    try {
      final String url = '${ApiMethodeCredentials.baseurl}exams/delete/$examId';
      final String response = await ApiHelper().deleteApiResponse(url);
      return _decodeMapResponse(response, fallbackError: 'Failed to delete exam.');
    } catch (e, stackTrace) {
      debugPrint('deleteExam error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to delete exam.'};
    }
  }

  Future getSubjects({
    String? name,
    int? status,
  }) async {
    try {
      final Map<String, String> query = {
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
        if (status != null) 'status': status.toString(),
      };

      final Uri uri = Uri.parse('${ApiMethodeCredentials.baseurl}subjects/list')
          .replace(queryParameters: query.isEmpty ? null : query);

      final String response = await ApiHelper().getApiResponse(uri.toString());
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to load subjects.',
      );
    } catch (e, stackTrace) {
      debugPrint('getSubjects error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to load subjects.'};
    }
  }

  Future addSubject({
    required String name,
    int status = 1,
  }) async {
    try {
      final String url = '${ApiMethodeCredentials.baseurl}subjects/add';
      final String response = await ApiHelper().postApiResponse(
        url,
        {
          'name': name.trim(),
          'status': status,
        },
      );
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to add subject.',
      );
    } catch (e, stackTrace) {
      debugPrint('addSubject error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to add subject.'};
    }
  }

  Future updateSubject({
    required int subjectId,
    required String name,
    int status = 1,
  }) async {
    try {
      final String url = '${ApiMethodeCredentials.baseurl}subjects/update/$subjectId';
      final String response = await ApiHelper().putApiResponse(
        url,
        {
          'name': name.trim(),
          'status': status,
        }
      );
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to update subject.',
      );
    } catch (e, stackTrace) {
      debugPrint('updateSubject error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to update subject.'};
    }
  }

  Future deleteSubject({required int subjectId}) async {
    try {
      final String url = '${ApiMethodeCredentials.baseurl}subjects/delete/$subjectId';
      final String response = await ApiHelper().deleteApiResponse(url);
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to delete subject.',
      );
    } catch (e, stackTrace) {
      debugPrint('deleteSubject error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to delete subject.'};
    }
  }

  Future getMarkList({
    int? examId,
    int? studentId,
    int? teacherId,
  }) async {
    try {
      final Map<String, String> query = {
        if (examId != null) 'exam_id': examId.toString(),
        if (studentId != null) 'student_id': studentId.toString(),
        if (teacherId != null) 'teacher_id': teacherId.toString(),
      };

      final Uri uri = Uri.parse('${ApiMethodeCredentials.baseurl}mark-list/list')
          .replace(queryParameters: query.isEmpty ? null : query);

      final String response = await ApiHelper().getApiResponse(uri.toString());
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to load mark list.',
      );
    } catch (e, stackTrace) {
      debugPrint('getMarkList error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to load mark list.'};
    }
  }

  Future getFeeCollections({
    int? parentId,
    int? studentId,
    int? paidStatus,
    int? verifiedStatus,
  }) async {
    try {
      final Map<String, String> query = {
        if (parentId != null) 'parent_id': parentId.toString(),
        if (studentId != null) 'student_id': studentId.toString(),
        if (paidStatus != null) 'paid_status': paidStatus.toString(),
        if (verifiedStatus != null) 'verified_status': verifiedStatus.toString(),
      };

      final Uri uri = Uri.parse('${ApiMethodeCredentials.baseurl}fee-collection/list')
          .replace(queryParameters: query.isEmpty ? null : query);

      final String response = await ApiHelper().getApiResponse(uri.toString());
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to load fee collections.',
      );
    } catch (e, stackTrace) {
      debugPrint('getFeeCollections error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to load fee collections.'};
    }
  }

  Future addFeeCollection({
    required String name,
    required String description,
    required int parentId,
    required int studentId,
    required double amount,
    required int paidStatus,
    required int verifiedStatus,
    required String remarks,
  }) async {
    try {
      final String url = '${ApiMethodeCredentials.baseurl}fee-collection/add';
      final String response = await ApiHelper().postApiResponse(
        url,
        {
          'name': name.trim(),
          'description': description.trim(),
          'parent_id': parentId,
          'student_id': studentId,
          'amount': amount,
          'paid_status': paidStatus,
          'verified_status': verifiedStatus,
          'remarks': remarks.trim(),
        },
      );
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to add fee collection.',
      );
    } catch (e, stackTrace) {
      debugPrint('addFeeCollection error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to add fee collection.'};
    }
  }

  Future updateFeeCollection({
    required int feeId,
    required String name,
    required String description,
    required int parentId,
    required int studentId,
    required double amount,
    required int paidStatus,
    required int verifiedStatus,
    required String remarks,
  }) async {
    try {
      final String url =
          '${ApiMethodeCredentials.baseurl}fee-collection/update/$feeId';
      final String response = await ApiHelper().putApiResponse(
        url,
        {
          'name': name.trim(),
          'description': description.trim(),
          'parent_id': parentId,
          'student_id': studentId,
          'amount': amount,
          'paid_status': paidStatus,
          'verified_status': verifiedStatus,
          'remarks': remarks.trim(),
        },
       
      );
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to update fee collection.',
      );
    } catch (e, stackTrace) {
      debugPrint('updateFeeCollection error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to update fee collection.'};
    }
  }

  Future deleteFeeCollection({required int feeId}) async {
    try {
      final String url =
          '${ApiMethodeCredentials.baseurl}fee-collection/delete/$feeId';
      final String response = await ApiHelper().deleteApiResponse(url);
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to delete fee collection.',
      );
    } catch (e, stackTrace) {
      debugPrint('deleteFeeCollection error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to delete fee collection.'};
    }
  }
}