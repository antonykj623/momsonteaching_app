import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../views/utilities/apicredentials.dart';
import '../super_admin_model/class_list_entity.dart';
import '../super_admin_model/division_list_entity.dart';
import '../super_admin_model/s_admin_attendance_report_entity.dart';
import '../super_admin_model/teachers_list_entity.dart';
import '../super_admin_model/working_hour_report_entity.dart';
import '../web/api_helper.dart';
import 'StudentServices.dart';

class Superadminservices {
  Superadminservices();

  Future<ClassListEntity> getSchoolClasses() async {
    ClassListEntity entity = ClassListEntity();

    try {
      final Uri uri = Uri.parse(
        '${ApiMethodeCredentials.baseurl}${ApiMethodeCredentials.classlist}',
      );
      final String response = await ApiHelper().getApiResponse(uri.toString());
      final dynamic decoded = jsonDecode(response);

      if (decoded is Map<String, dynamic>) {
        entity = ClassListEntity.fromJson(decoded);
      }
      return entity;
    } catch (e, stackTrace) {
      debugPrint('getSchoolClasses error: $e');
      debugPrint('$stackTrace');
      return entity;
    }
  }

  Future<DivisionListEntity> getDivisionsByClass(String classId) async {
    DivisionListEntity entity = DivisionListEntity();

    try {
      final Uri uri = Uri.parse(
        '${ApiMethodeCredentials.baseurl}${ApiMethodeCredentials.divisionlist}',
      ).replace(
        queryParameters: {
          'class_id': classId.trim(),
        },
      );
      final String response = await ApiHelper().getApiResponse(uri.toString());
      final dynamic decoded = jsonDecode(response);

      if (decoded is Map<String, dynamic>) {
        entity = DivisionListEntity.fromJson(decoded);
      }
      return entity;
    } catch (e, stackTrace) {
      debugPrint('getDivisionsByClass error: $e');
      debugPrint('$stackTrace');
      return entity;
    }
  }

  Future<SAdminAttendanceReportEntity> getAttendanceReport({
    required String classId,
    required String divisionId,
    required String createdAt,
  }) async {
    SAdminAttendanceReportEntity entity = SAdminAttendanceReportEntity();

    try {
      final Uri uri = Uri.parse(
        '${ApiMethodeCredentials.baseurl}attendance/list',
      ).replace(
        queryParameters: {
          'class_id': classId.trim(),
          'division_id': divisionId.trim(),
          'created_at': createdAt.trim(),
        },
      );
      final String response = await ApiHelper().getApiResponse(uri.toString());
      final dynamic decoded = jsonDecode(response);

      if (decoded is Map<String, dynamic>) {
        entity = SAdminAttendanceReportEntity.fromJson(decoded);
      }
      return entity;
    } catch (e, stackTrace) {
      debugPrint('getAttendanceReport error: $e');
      debugPrint('$stackTrace');
      return entity;
    }
  }

  Future<TeachersListEntity> getTeachersByType({int userType = 3}) async {
    TeachersListEntity entity = TeachersListEntity();

    try {
      final String baseUrl = ApiMethodeCredentials.baseurl.endsWith('/')
          ? ApiMethodeCredentials.baseurl
          : '${ApiMethodeCredentials.baseurl}/';
      final Uri uri = Uri.parse('${baseUrl}user/getUserbyType/$userType');
      final String response = await ApiHelper().getApiResponse(uri.toString());
      final dynamic decoded = jsonDecode(response);

      if (decoded is Map<String, dynamic>) {
        entity = TeachersListEntity.fromJson(decoded);
      }
      return entity;
    } catch (e, stackTrace) {
      debugPrint('getTeachersByType error: $e');
      debugPrint('$stackTrace');
      return entity;
    }
  }

  Future<TeachersListEntity> getAdminByType({int userType = 2}) async {
    TeachersListEntity entity = TeachersListEntity();

    try {
      final String baseUrl = ApiMethodeCredentials.baseurl.endsWith('/')
          ? ApiMethodeCredentials.baseurl
          : '${ApiMethodeCredentials.baseurl}/';
      final Uri uri = Uri.parse('${baseUrl}user/getUserbyType/$userType');
      final String response = await ApiHelper().getApiResponse(uri.toString());
      final dynamic decoded = jsonDecode(response);

      if (decoded is Map<String, dynamic>) {
        entity = TeachersListEntity.fromJson(decoded);
      }
      return entity;
    } catch (e, stackTrace) {
      debugPrint('getTeachersByType error: $e');
      debugPrint('$stackTrace');
      return entity;
    }
  }

  Future<WorkingHourReportEntity> getTeacherWorkingHours({
    required String teacherId,
    required int year,
    required int month,
    String? classId,
    String? divisionId,
    String? subjectId,
    String? studentId,
    String? meetingId,
  }) async {
    WorkingHourReportEntity entity = WorkingHourReportEntity();

    try {
      final String baseUrl = ApiMethodeCredentials.baseurl.endsWith('/')
          ? ApiMethodeCredentials.baseurl
          : '${ApiMethodeCredentials.baseurl}/';

      final Map<String, String> queryParameters = {
        'teacher_id': teacherId.trim(),
        'year': year.toString(),
        'month': month.toString(),
        if (classId != null && classId.trim().isNotEmpty)
          'class_id': classId.trim(),
        if (divisionId != null && divisionId.trim().isNotEmpty)
          'division_id': divisionId.trim(),
        if (subjectId != null && subjectId.trim().isNotEmpty)
          'subject_id': subjectId.trim(),
        if (studentId != null && studentId.trim().isNotEmpty)
          'student_id': studentId.trim(),
        if (meetingId != null && meetingId.trim().isNotEmpty)
          'meeting_id': meetingId.trim(),
      };

      final Uri uri = Uri.parse('${baseUrl}teacher-working-hours/list')
          .replace(queryParameters: queryParameters);

      final String response = await ApiHelper().getApiResponse(uri.toString());
      final dynamic decoded = jsonDecode(response);

      if (decoded is Map<String, dynamic>) {
        entity = WorkingHourReportEntity.fromJson(decoded);
      }
      return entity;
    } catch (e, stackTrace) {
      debugPrint('getTeacherWorkingHours error: $e');
      debugPrint('$stackTrace');
      return entity;
    }
  }
}