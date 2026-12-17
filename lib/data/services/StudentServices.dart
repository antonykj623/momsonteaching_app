import 'dart:collection';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:momsonteaching_app/data/model_datas/examlist_entity.dart';
import 'package:momsonteaching_app/data/model_datas/home_work_list_entity.dart';
import 'package:momsonteaching_app/data/model_datas/parent_child_attendance_entity.dart';
import 'package:momsonteaching_app/data/model_datas/studentdata_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../views/utilities/apicredentials.dart';
import '../../views/utilities/utils.dart';
import '../model_datas/classmeeting_entity.dart';
import '../model_datas/fee_collection_entity.dart';
import '../model_datas/important_notes_entity.dart';
import '../web/api_helper.dart';

class StudentService{

  StudentService();



  Future<StudentdataEntity> getChildrenData(
      ) async {
    int userTypeCode=0;

    StudentdataEntity studentEntity=new StudentdataEntity();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? user_id = prefs.getString(Utils.user_id) ??"";


    try {
      String response = await ApiHelper().getApiResponse(
          ApiMethodeCredentials.baseurl + ApiMethodeCredentials.studentlist+"?parent_id="+user_id.toString());
      studentEntity = StudentdataEntity.fromJson(jsonDecode(response));

      return studentEntity;
    }
    catch( e,stackTrace)
    {
      return studentEntity;
    }

  }

  Future<ClassmeetingEntity> getMeetinglinks(String class_id,String division_id
      ) async {


    ClassmeetingEntity studentEntity=new ClassmeetingEntity();
    final SharedPreferences prefs = await SharedPreferences.getInstance();



    try {
      String response = await ApiHelper().getApiResponse(
          ApiMethodeCredentials.baseurl + ApiMethodeCredentials.classmeetinglist+"?class_id="+class_id+"&division_id="+division_id);



      studentEntity = ClassmeetingEntity.fromJson(jsonDecode(response));



      return studentEntity;
    }
    catch( e,stackTrace)
    {
      return studentEntity;
    }

  }


  Future<ClassmeetingEntity> getMeetinglinksByStudent(String student_id
      ) async {


    ClassmeetingEntity studentEntity=new ClassmeetingEntity();
    final SharedPreferences prefs = await SharedPreferences.getInstance();



    try {
      String response = await ApiHelper().getApiResponse(
          ApiMethodeCredentials.baseurl + ApiMethodeCredentials.classmeetinglist+"?student_id="+student_id);



      studentEntity = ClassmeetingEntity.fromJson(jsonDecode(response));



      return studentEntity;
    }
    catch( e,stackTrace)
    {
      return studentEntity;
    }

  }



  Future<ExamlistEntity> getExamLinksByStudent(String student_id
      ) async {


    ExamlistEntity studentEntity=new ExamlistEntity();
    final SharedPreferences prefs = await SharedPreferences.getInstance();

String date_conduct=Utils().getCurrentDateYmd();

    try {
      String response = await ApiHelper().getApiResponse(
          ApiMethodeCredentials.baseurl + ApiMethodeCredentials.examlist+"?student_id="+student_id+"&conduct_date="+date_conduct);



      studentEntity = ExamlistEntity.fromJson(jsonDecode(response));



      return studentEntity;
    }
    catch( e,stackTrace)
    {
      return studentEntity;
    }

  }


  Future<ExamlistEntity> getExamLinksByDivision(String division_id,String class_id
      ) async {


    ExamlistEntity studentEntity=new ExamlistEntity();
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    String date_conduct=Utils().getCurrentDateYmd();

    try {
      String response = await ApiHelper().getApiResponse(
          ApiMethodeCredentials.baseurl + ApiMethodeCredentials.examlist+"?class_id="+class_id+"&division_id="+division_id+"&conduct_date="+date_conduct);



      studentEntity = ExamlistEntity.fromJson(jsonDecode(response));



      return studentEntity;
    }
    catch( e,stackTrace)
    {
      return studentEntity;
    }

  }

  Future<HomeWorkListEntity> getHomeworkByStudent(String student_id) async {
    HomeWorkListEntity homeworkEntity = HomeWorkListEntity();
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    try {
      String response = await ApiHelper().getApiResponse(
        ApiMethodeCredentials.baseurl +
            ApiMethodeCredentials.homeworks +
            "?student_id=" +
            student_id,
      );

      homeworkEntity = HomeWorkListEntity.fromJson(jsonDecode(response));
      return homeworkEntity;
    } catch (e, stackTrace) {
      debugPrint('getHomeworkByStudent error: $e');
      debugPrint('$stackTrace');
      return homeworkEntity;
    }
  }

  Future<HomeWorkListEntity> getHomeworkByDivision(
      String division_id,
      String class_id,
      ) async {
    HomeWorkListEntity homeworkEntity = HomeWorkListEntity();
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    try {
      String response = await ApiHelper().getApiResponse(
        ApiMethodeCredentials.baseurl +
            ApiMethodeCredentials.homeworks +
            "?class_id=" +
            class_id +
            "&division_id=" +
            division_id,
      );

      homeworkEntity = HomeWorkListEntity.fromJson(jsonDecode(response));
      return homeworkEntity;
    } catch (e, stackTrace) {
      debugPrint('getHomeworkByDivision error: $e');
      debugPrint('$stackTrace');
      return homeworkEntity;
    }
  }

  updateHomeworkStatus(

  String selectedStatus,
  String remarks,
  )
  {

  }



  Future<ImportantNotesEntity> getImportantNotesByDivision(
      String divisionId,
      String classId,
      ) async {
    ImportantNotesEntity notesEntity = ImportantNotesEntity();

    try {
      final String url =
          '${ApiMethodeCredentials.baseurl}${ApiMethodeCredentials.important_list}'
          '?class_id=${Uri.encodeComponent(classId)}&division_id=${Uri.encodeComponent(divisionId)}';

      final String response = await ApiHelper().getApiResponse(url);
      notesEntity = ImportantNotesEntity.fromJson(jsonDecode(response));
      return notesEntity;
    } catch (e, stackTrace) {
      debugPrint('getImportantNotesByDivision error: $e');
      debugPrint('$stackTrace');
      return notesEntity;
    }
  }

  Future<ImportantNotesEntity> getImportantNotesByStudent(
      String studentId,
      ) async {
    ImportantNotesEntity notesEntity = ImportantNotesEntity();

    try {
      final String url =
          '${ApiMethodeCredentials.baseurl}${ApiMethodeCredentials.important_list}'
          '?student_id=${Uri.encodeComponent(studentId)}';

      final String response = await ApiHelper().getApiResponse(url);
      notesEntity = ImportantNotesEntity.fromJson(jsonDecode(response));
      return notesEntity;
    } catch (e, stackTrace) {
      debugPrint('getImportantNotesByStudent error: $e');
      debugPrint('$stackTrace');
      return notesEntity;
    }
  }

  Future<FeeCollectionEntity> getFeeCollectionByStudent(
      String studentId,
      ) async {
    FeeCollectionEntity feeEntity = FeeCollectionEntity();

    try {
      final String url =
          '${ApiMethodeCredentials.baseurl}${ApiMethodeCredentials.getFees}'
          '?student_id=${Uri.encodeComponent(studentId)}';

      final String response = await ApiHelper().getApiResponse(url);
      feeEntity = FeeCollectionEntity.fromJson(jsonDecode(response));
      return feeEntity;
    } catch (e, stackTrace) {
      debugPrint('getFeeCollectionByStudent error: $e');
      debugPrint('$stackTrace');
      return feeEntity;
    }
  }

  Future<ParentChildAttendanceEntity> getAttendanceByStudent(
      String studentId,
      ) async {
    ParentChildAttendanceEntity attendanceEntity = ParentChildAttendanceEntity();

    try {
      final String url =
          '${ApiMethodeCredentials.baseurl}${ApiMethodeCredentials.attendancelist}'
          '?student_id=${Uri.encodeComponent(studentId)}';

      final String response = await ApiHelper().getApiResponse(url);
      attendanceEntity = ParentChildAttendanceEntity.fromJson(jsonDecode(response));
      return attendanceEntity;
    } catch (e, stackTrace) {
      debugPrint('getAttendanceByStudent error: $e');
      debugPrint('$stackTrace');
      return attendanceEntity;
    }
  }

}