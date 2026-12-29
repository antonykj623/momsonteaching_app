import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/model_datas/parent_child_attendance_entity.dart';

ParentChildAttendanceEntity $ParentChildAttendanceEntityFromJson(
    Map<String, dynamic> json) {
  final ParentChildAttendanceEntity parentChildAttendanceEntity = ParentChildAttendanceEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    parentChildAttendanceEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    parentChildAttendanceEntity.message = message;
  }
  final List<ParentChildAttendanceData>? data = (json['data'] as List<dynamic>?)
      ?.map(
          (e) =>
      jsonConvert.convert<ParentChildAttendanceData>(
          e) as ParentChildAttendanceData)
      .toList();
  if (data != null) {
    parentChildAttendanceEntity.data = data;
  }
  return parentChildAttendanceEntity;
}

Map<String, dynamic> $ParentChildAttendanceEntityToJson(
    ParentChildAttendanceEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.map((v) => v.toJson()).toList();
  return data;
}

extension ParentChildAttendanceEntityExtension on ParentChildAttendanceEntity {
  ParentChildAttendanceEntity copyWith({
    bool? success,
    String? message,
    List<ParentChildAttendanceData>? data,
  }) {
    return ParentChildAttendanceEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data;
  }
}

ParentChildAttendanceData $ParentChildAttendanceDataFromJson(
    Map<String, dynamic> json) {
  final ParentChildAttendanceData parentChildAttendanceData = ParentChildAttendanceData();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    parentChildAttendanceData.id = id;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    parentChildAttendanceData.classId = classId;
  }
  final int? divisionId = jsonConvert.convert<int>(json['division_id']);
  if (divisionId != null) {
    parentChildAttendanceData.divisionId = divisionId;
  }
  final int? studentId = jsonConvert.convert<int>(json['student_id']);
  if (studentId != null) {
    parentChildAttendanceData.studentId = studentId;
  }
  final int? teacherId = jsonConvert.convert<int>(json['teacher_id']);
  if (teacherId != null) {
    parentChildAttendanceData.teacherId = teacherId;
  }
  final int? present = jsonConvert.convert<int>(json['present']);
  if (present != null) {
    parentChildAttendanceData.present = present;
  }
  final int? absent = jsonConvert.convert<int>(json['absent']);
  if (absent != null) {
    parentChildAttendanceData.absent = absent;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    parentChildAttendanceData.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    parentChildAttendanceData.updatedAt = updatedAt;
  }
  final ParentChildAttendanceDataStudent? student = jsonConvert.convert<
      ParentChildAttendanceDataStudent>(json['student']);
  if (student != null) {
    parentChildAttendanceData.student = student;
  }
  final ParentChildAttendanceDataSchoolClass? schoolClass = jsonConvert.convert<
      ParentChildAttendanceDataSchoolClass>(json['school_class']);
  if (schoolClass != null) {
    parentChildAttendanceData.schoolClass = schoolClass;
  }
  final ParentChildAttendanceDataDivision? division = jsonConvert.convert<
      ParentChildAttendanceDataDivision>(json['division']);
  if (division != null) {
    parentChildAttendanceData.division = division;
  }
  return parentChildAttendanceData;
}

Map<String, dynamic> $ParentChildAttendanceDataToJson(
    ParentChildAttendanceData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['class_id'] = entity.classId;
  data['division_id'] = entity.divisionId;
  data['student_id'] = entity.studentId;
  data['teacher_id'] = entity.teacherId;
  data['present'] = entity.present;
  data['absent'] = entity.absent;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  data['student'] = entity.student?.toJson();
  data['school_class'] = entity.schoolClass?.toJson();
  data['division'] = entity.division?.toJson();
  return data;
}

extension ParentChildAttendanceDataExtension on ParentChildAttendanceData {
  ParentChildAttendanceData copyWith({
    int? id,
    int? classId,
    int? divisionId,
    int? studentId,
    int? teacherId,
    int? present,
    int? absent,
    String? createdAt,
    String? updatedAt,
    ParentChildAttendanceDataStudent? student,
    ParentChildAttendanceDataSchoolClass? schoolClass,
    ParentChildAttendanceDataDivision? division,
  }) {
    return ParentChildAttendanceData()
      ..id = id ?? this.id
      ..classId = classId ?? this.classId
      ..divisionId = divisionId ?? this.divisionId
      ..studentId = studentId ?? this.studentId
      ..teacherId = teacherId ?? this.teacherId
      ..present = present ?? this.present
      ..absent = absent ?? this.absent
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt
      ..student = student ?? this.student
      ..schoolClass = schoolClass ?? this.schoolClass
      ..division = division ?? this.division;
  }
}

ParentChildAttendanceDataStudent $ParentChildAttendanceDataStudentFromJson(
    Map<String, dynamic> json) {
  final ParentChildAttendanceDataStudent parentChildAttendanceDataStudent = ParentChildAttendanceDataStudent();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    parentChildAttendanceDataStudent.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    parentChildAttendanceDataStudent.name = name;
  }
  final int? classId = jsonConvert.convert<int>(json['class']);
  if (classId != null) {
    parentChildAttendanceDataStudent.classId = classId;
  }
  final int? division = jsonConvert.convert<int>(json['division']);
  if (division != null) {
    parentChildAttendanceDataStudent.division = division;
  }
  final int? parentId = jsonConvert.convert<int>(json['parent_id']);
  if (parentId != null) {
    parentChildAttendanceDataStudent.parentId = parentId;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    parentChildAttendanceDataStudent.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    parentChildAttendanceDataStudent.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    parentChildAttendanceDataStudent.updatedAt = updatedAt;
  }
  return parentChildAttendanceDataStudent;
}

Map<String, dynamic> $ParentChildAttendanceDataStudentToJson(
    ParentChildAttendanceDataStudent entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['class'] = entity.classId;
  data['division'] = entity.division;
  data['parent_id'] = entity.parentId;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension ParentChildAttendanceDataStudentExtension on ParentChildAttendanceDataStudent {
  ParentChildAttendanceDataStudent copyWith({
    int? id,
    String? name,
    int? classId,
    int? division,
    int? parentId,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return ParentChildAttendanceDataStudent()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..classId = classId ?? this.classId
      ..division = division ?? this.division
      ..parentId = parentId ?? this.parentId
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}

ParentChildAttendanceDataSchoolClass $ParentChildAttendanceDataSchoolClassFromJson(
    Map<String, dynamic> json) {
  final ParentChildAttendanceDataSchoolClass parentChildAttendanceDataSchoolClass = ParentChildAttendanceDataSchoolClass();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    parentChildAttendanceDataSchoolClass.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    parentChildAttendanceDataSchoolClass.name = name;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    parentChildAttendanceDataSchoolClass.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    parentChildAttendanceDataSchoolClass.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    parentChildAttendanceDataSchoolClass.updatedAt = updatedAt;
  }
  return parentChildAttendanceDataSchoolClass;
}

Map<String, dynamic> $ParentChildAttendanceDataSchoolClassToJson(
    ParentChildAttendanceDataSchoolClass entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension ParentChildAttendanceDataSchoolClassExtension on ParentChildAttendanceDataSchoolClass {
  ParentChildAttendanceDataSchoolClass copyWith({
    int? id,
    String? name,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return ParentChildAttendanceDataSchoolClass()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}

ParentChildAttendanceDataDivision $ParentChildAttendanceDataDivisionFromJson(
    Map<String, dynamic> json) {
  final ParentChildAttendanceDataDivision parentChildAttendanceDataDivision = ParentChildAttendanceDataDivision();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    parentChildAttendanceDataDivision.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    parentChildAttendanceDataDivision.name = name;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    parentChildAttendanceDataDivision.classId = classId;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    parentChildAttendanceDataDivision.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    parentChildAttendanceDataDivision.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    parentChildAttendanceDataDivision.updatedAt = updatedAt;
  }
  return parentChildAttendanceDataDivision;
}

Map<String, dynamic> $ParentChildAttendanceDataDivisionToJson(
    ParentChildAttendanceDataDivision entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['class_id'] = entity.classId;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension ParentChildAttendanceDataDivisionExtension on ParentChildAttendanceDataDivision {
  ParentChildAttendanceDataDivision copyWith({
    int? id,
    String? name,
    int? classId,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return ParentChildAttendanceDataDivision()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..classId = classId ?? this.classId
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}