import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../views/utilities/apicredentials.dart';
import '../../views/utilities/utils.dart';
import '../web/api_helper.dart';


class TeacherService {
  final ApiHelper _apiHelper;

  TeacherService({ApiHelper? apiHelper}) : _apiHelper = apiHelper ?? ApiHelper();

  Future<int?> getStoredTeacherId() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String raw = (prefs.getString(Utils.user_id) ?? '').trim();
    return int.tryParse(raw);
  }

  Map<String, dynamic> _decodeMapResponse(
      String raw, {
        required String fallbackError,
      }) {
    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        decoded.putIfAbsent('success', () => true);
        return decoded;
      }
      return {'success': true, 'data': decoded};
    } catch (_) {
      return {
        'success': false,
        'message': raw.trim().isNotEmpty ? raw.trim() : fallbackError,
      };
    }
  }

  Future getAssignedClasses({int? teacherId}) async {
    try {
      final int? resolvedTeacherId = teacherId ?? await getStoredTeacherId();
      final Uri uri = Uri.parse(
        '${ApiMethodeCredentials.baseurl}teacher-class-assigned/list',
      ).replace(
        queryParameters: resolvedTeacherId != null
            ? {'teacher_id': resolvedTeacherId.toString()}
            : null,
      );

      final String response = await _apiHelper.getApiResponse(uri.toString());
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to load assigned classes.',
      );
    } catch (e, stackTrace) {
      debugPrint('getAssignedClasses error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to load assigned classes.'};
    }
  }

  Future getStudentsByClassDivision({
    required int classId,
    required int divisionId,
  }) async {
    try {
      final Uri uri = Uri.parse('${ApiMethodeCredentials.baseurl}students/list')
          .replace(
        queryParameters: {
          'class_id': classId.toString(),
          'division_id': divisionId.toString(),
        },
      );

      final String response = await _apiHelper.getApiResponse(uri.toString());
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to load students.',
      );
    } catch (e, stackTrace) {
      debugPrint('getStudentsByClassDivision error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to load students.'};
    }
  }

  Future addAttendance(
 List records,
  ) async {
  try {
  final String url = '${ApiMethodeCredentials.baseurl}attendance/add';
  final String response = await _apiHelper.postApiResponse(url, records);
  return _decodeMapResponse(
  response,
  fallbackError: 'Failed to submit attendance.',
  );
  } catch (e, stackTrace) {
  debugPrint('addAttendance error: $e');
  debugPrint('$stackTrace');
  return {'success': false, 'message': 'Failed to submit attendance.'};
  }
  }

  Future getAttendanceList({
  int? classId,
  int? divisionId,
  int? teacherId,
  String? createdAt, // YYYY-MM-DD
  int? present,
  int? absent,
  int? late,
  }) async {
  try {
  final Map<String, String> query = {
  if (classId != null) 'class_id': classId.toString(),
  if (divisionId != null) 'division_id': divisionId.toString(),
  if (teacherId != null) 'teacher_id': teacherId.toString(),
  if (createdAt != null && createdAt.trim().isNotEmpty)
  'created_at': createdAt.trim(),
  if (present != null) 'present': present.toString(),
  if (absent != null) 'absent': absent.toString(),
  if (late != null) 'late': late.toString(),
  };

  final Uri uri = Uri.parse('${ApiMethodeCredentials.baseurl}attendance/list')
      .replace(queryParameters: query.isEmpty ? null : query);

  final String response = await _apiHelper.getApiResponse(uri.toString());
  return _decodeMapResponse(
  response,
  fallbackError: 'Failed to load attendance.',
  );
  } catch (e, stackTrace) {
  debugPrint('getAttendanceList error: $e');
  debugPrint('$stackTrace');
  return {'success': false, 'message': 'Failed to load attendance.'};
  }
  }

  Future updateAttendance({
  required int attendanceId,
  required int studentId,
  required int classId,
  required int divisionId,
  required int teacherId,
  required int present,
  required int absent,
  required int late,
  }) async {
  try {
  final String url =
  '${ApiMethodeCredentials.baseurl}attendance/update/$attendanceId';
  final String response = await _apiHelper.putApiResponse(
  url,
  {
  'student_id': studentId,
  'class_id': classId,
  'division_id': divisionId,
  'teacher_id': teacherId,
  'present': present,
  'absent': absent,
  'late': late,
  },

  );
  return _decodeMapResponse(
  response,
  fallbackError: 'Failed to update attendance.',
  );
  } catch (e, stackTrace) {
  debugPrint('updateAttendance error: $e');
  debugPrint('$stackTrace');
  return {'success': false, 'message': 'Failed to update attendance.'};
  }
  }

  Future deleteAttendance({
  required int attendanceId,
  }) async {
  try {
  final String url =
  '${ApiMethodeCredentials.baseurl}attendance/delete/$attendanceId';
  final String response = await _apiHelper.deleteApiResponse(url);
  return _decodeMapResponse(
  response,
  fallbackError: 'Failed to delete attendance.',
  );
  } catch (e, stackTrace) {
  debugPrint('deleteAttendance error: $e');
  debugPrint('$stackTrace');
  return {'success': false, 'message': 'Failed to delete attendance.'};
  }
  }

  Future getHomeworks({
    int? teacherId,
    int? classId,
    int? divisionId,
    int? completionStatus,
  }) async {
    try {
      final int? resolvedTeacherId = teacherId ?? await getStoredTeacherId();
      final Map<String, String> query = {
        if (resolvedTeacherId != null) 'teacher_id': resolvedTeacherId.toString(),
        if (classId != null) 'class_id': classId.toString(),
        if (divisionId != null) 'division_id': divisionId.toString(),
        if (completionStatus != null)
          'completion_status': completionStatus.toString(),
      };

      final Uri uri = Uri.parse('${ApiMethodeCredentials.baseurl}homeworks/list')
          .replace(queryParameters: query.isEmpty ? null : query);

      final String response = await _apiHelper.getApiResponse(uri.toString());
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to load homeworks.',
      );
    } catch (e, stackTrace) {
      debugPrint('getHomeworks error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to load homeworks.'};
    }
  }

  Future addHomework({
    required String title,
    required String description,
    required int classId,
    required int divisionId,
    required int teacherId,
    int studentId = 0,
    required int completionStatus,
    String remarks = '',
    File? file,
  }) async {
    try {
      final Uri uri = Uri.parse('${ApiMethodeCredentials.baseurl}homeworks/add');
      final Map<String, String> fields = {
        'title': title.trim(),
        'description': description.trim(),
        'class_id': classId.toString(),
        'division_id': divisionId.toString(),
        'teacher_id': teacherId.toString(),
        'student_id': studentId.toString(),
        'completion_status': completionStatus.toString(),
        'remarks': remarks.trim(),
      };

      return await _sendMultipartHomework(
        method: 'POST',
        uri: uri,
        fields: fields,
        file: file,
        fallbackError: 'Failed to add homework.',
      );
    } catch (e, stackTrace) {
      debugPrint('addHomework error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to add homework.'};
    }
  }

  Future updateHomework({
    required int homeworkId,
    required String title,
    required String description,
    required int classId,
    required int divisionId,
    required int teacherId,
    int studentId = 0,
    required int completionStatus,
    String remarks = '',
    File? file,
  }) async {
    try {
      final Uri uri =
      Uri.parse('${ApiMethodeCredentials.baseurl}homeworks/update/$homeworkId');
      final Map<String, String> fields = {
        'title': title.trim(),
        'description': description.trim(),
        'class_id': classId.toString(),
        'division_id': divisionId.toString(),
        'teacher_id': teacherId.toString(),
        'student_id': studentId.toString(),
        'completion_status': completionStatus.toString(),
        'remarks': remarks.trim(),
      };

      return await _sendMultipartHomework(
        method: 'POST',
        uri: uri,
        fields: fields,
        file: file,
        fallbackError: 'Failed to update homework.',
      );
    } catch (e, stackTrace) {
      debugPrint('updateHomework error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to update homework.'};
    }
  }

  Future deleteHomework({
    required int homeworkId,
  }) async {
    try {
      final String url =
          '${ApiMethodeCredentials.baseurl}homeworks/delete/$homeworkId';
      final String response = await _apiHelper.deleteApiResponse(url);
      return _decodeMapResponse(
        response,
        fallbackError: 'Failed to delete homework.',
      );
    } catch (e, stackTrace) {
      debugPrint('deleteHomework error: $e');
      debugPrint('$stackTrace');
      return {'success': false, 'message': 'Failed to delete homework.'};
    }
  }

  Future _sendMultipartHomework({
    required String method,
    required Uri uri,
    required Map<String, String> fields,
    File? file,
    required String fallbackError,
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String token = (prefs.getString('token') ??
        prefs.getString('auth_token') ??
        prefs.getString('bearer_token') ??
        prefs.getString(Utils.token_key ?? '') ??
        '')
        .trim();

    final http.MultipartRequest request = http.MultipartRequest(method, uri);
    request.headers['Accept'] = 'application/json';
    if (token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.fields.addAll(fields);

    if (file != null && await file.exists()) {
      request.files.add(
        await http.MultipartFile.fromPath('File', file.path),
      );
    }

    final http.StreamedResponse streamed = await request.send();
    final String body = await streamed.stream.bytesToString();
    final Map<String, dynamic> decoded = _decodeMapResponse(
      body,
      fallbackError: fallbackError,
    );
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      decoded['success'] = false;
      decoded.putIfAbsent('message', () => fallbackError);
    }
    return decoded;
  }
}