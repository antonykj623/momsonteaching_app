import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/super_admin_model/s_admin_attendance_report_entity.dart';

SAdminAttendanceReportEntity $SAdminAttendanceReportEntityFromJson(
    Map<String, dynamic> json) {
  final SAdminAttendanceReportEntity sAdminAttendanceReportEntity = SAdminAttendanceReportEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    sAdminAttendanceReportEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    sAdminAttendanceReportEntity.message = message;
  }
  final List<SAdminAttendanceReportData>? data = (json['data'] as List<
      dynamic>?)?.map(
          (e) =>
      jsonConvert.convert<SAdminAttendanceReportData>(
          e) as SAdminAttendanceReportData).toList();
  if (data != null) {
    sAdminAttendanceReportEntity.data = data;
  }
  return sAdminAttendanceReportEntity;
}

Map<String, dynamic> $SAdminAttendanceReportEntityToJson(
    SAdminAttendanceReportEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.map((v) => v.toJson()).toList();
  return data;
}

extension SAdminAttendanceReportEntityExtension on SAdminAttendanceReportEntity {
  SAdminAttendanceReportEntity copyWith({
    bool? success,
    String? message,
    List<SAdminAttendanceReportData>? data,
  }) {
    return SAdminAttendanceReportEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data;
  }
}

SAdminAttendanceReportData $SAdminAttendanceReportDataFromJson(
    Map<String, dynamic> json) {
  final SAdminAttendanceReportData sAdminAttendanceReportData = SAdminAttendanceReportData();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    sAdminAttendanceReportData.id = id;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    sAdminAttendanceReportData.classId = classId;
  }
  final int? divisionId = jsonConvert.convert<int>(json['division_id']);
  if (divisionId != null) {
    sAdminAttendanceReportData.divisionId = divisionId;
  }
  final int? studentId = jsonConvert.convert<int>(json['student_id']);
  if (studentId != null) {
    sAdminAttendanceReportData.studentId = studentId;
  }
  final int? teacherId = jsonConvert.convert<int>(json['teacher_id']);
  if (teacherId != null) {
    sAdminAttendanceReportData.teacherId = teacherId;
  }
  final int? present = jsonConvert.convert<int>(json['present']);
  if (present != null) {
    sAdminAttendanceReportData.present = present;
  }
  final int? absent = jsonConvert.convert<int>(json['absent']);
  if (absent != null) {
    sAdminAttendanceReportData.absent = absent;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    sAdminAttendanceReportData.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    sAdminAttendanceReportData.updatedAt = updatedAt;
  }
  final SAdminAttendanceReportDataStudent? student = jsonConvert.convert<
      SAdminAttendanceReportDataStudent>(json['student']);
  if (student != null) {
    sAdminAttendanceReportData.student = student;
  }
  final SAdminAttendanceReportDataSchoolClass? schoolClass = jsonConvert
      .convert<SAdminAttendanceReportDataSchoolClass>(json['school_class']);
  if (schoolClass != null) {
    sAdminAttendanceReportData.schoolClass = schoolClass;
  }
  final SAdminAttendanceReportDataDivision? division = jsonConvert.convert<
      SAdminAttendanceReportDataDivision>(json['division']);
  if (division != null) {
    sAdminAttendanceReportData.division = division;
  }
  return sAdminAttendanceReportData;
}

Map<String, dynamic> $SAdminAttendanceReportDataToJson(
    SAdminAttendanceReportData entity) {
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

extension SAdminAttendanceReportDataExtension on SAdminAttendanceReportData {
  SAdminAttendanceReportData copyWith({
    int? id,
    int? classId,
    int? divisionId,
    int? studentId,
    int? teacherId,
    int? present,
    int? absent,
    String? createdAt,
    String? updatedAt,
    SAdminAttendanceReportDataStudent? student,
    SAdminAttendanceReportDataSchoolClass? schoolClass,
    SAdminAttendanceReportDataDivision? division,
  }) {
    return SAdminAttendanceReportData()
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

SAdminAttendanceReportDataStudent $SAdminAttendanceReportDataStudentFromJson(
    Map<String, dynamic> json) {
  final SAdminAttendanceReportDataStudent sAdminAttendanceReportDataStudent = SAdminAttendanceReportDataStudent();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    sAdminAttendanceReportDataStudent.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    sAdminAttendanceReportDataStudent.name = name;
  }
  final int? classId = jsonConvert.convert<int>(json['class']);
  if (classId != null) {
    sAdminAttendanceReportDataStudent.classId = classId;
  }
  final int? division = jsonConvert.convert<int>(json['division']);
  if (division != null) {
    sAdminAttendanceReportDataStudent.division = division;
  }
  final int? parentId = jsonConvert.convert<int>(json['parent_id']);
  if (parentId != null) {
    sAdminAttendanceReportDataStudent.parentId = parentId;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    sAdminAttendanceReportDataStudent.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    sAdminAttendanceReportDataStudent.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    sAdminAttendanceReportDataStudent.updatedAt = updatedAt;
  }
  return sAdminAttendanceReportDataStudent;
}

Map<String, dynamic> $SAdminAttendanceReportDataStudentToJson(
    SAdminAttendanceReportDataStudent entity) {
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

extension SAdminAttendanceReportDataStudentExtension on SAdminAttendanceReportDataStudent {
  SAdminAttendanceReportDataStudent copyWith({
    int? id,
    String? name,
    int? classId,
    int? division,
    int? parentId,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return SAdminAttendanceReportDataStudent()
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

SAdminAttendanceReportDataSchoolClass $SAdminAttendanceReportDataSchoolClassFromJson(
    Map<String, dynamic> json) {
  final SAdminAttendanceReportDataSchoolClass sAdminAttendanceReportDataSchoolClass = SAdminAttendanceReportDataSchoolClass();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    sAdminAttendanceReportDataSchoolClass.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    sAdminAttendanceReportDataSchoolClass.name = name;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    sAdminAttendanceReportDataSchoolClass.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    sAdminAttendanceReportDataSchoolClass.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    sAdminAttendanceReportDataSchoolClass.updatedAt = updatedAt;
  }
  return sAdminAttendanceReportDataSchoolClass;
}

Map<String, dynamic> $SAdminAttendanceReportDataSchoolClassToJson(
    SAdminAttendanceReportDataSchoolClass entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension SAdminAttendanceReportDataSchoolClassExtension on SAdminAttendanceReportDataSchoolClass {
  SAdminAttendanceReportDataSchoolClass copyWith({
    int? id,
    String? name,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return SAdminAttendanceReportDataSchoolClass()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}

SAdminAttendanceReportDataDivision $SAdminAttendanceReportDataDivisionFromJson(
    Map<String, dynamic> json) {
  final SAdminAttendanceReportDataDivision sAdminAttendanceReportDataDivision = SAdminAttendanceReportDataDivision();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    sAdminAttendanceReportDataDivision.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    sAdminAttendanceReportDataDivision.name = name;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    sAdminAttendanceReportDataDivision.classId = classId;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    sAdminAttendanceReportDataDivision.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    sAdminAttendanceReportDataDivision.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    sAdminAttendanceReportDataDivision.updatedAt = updatedAt;
  }
  return sAdminAttendanceReportDataDivision;
}

Map<String, dynamic> $SAdminAttendanceReportDataDivisionToJson(
    SAdminAttendanceReportDataDivision entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['class_id'] = entity.classId;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension SAdminAttendanceReportDataDivisionExtension on SAdminAttendanceReportDataDivision {
  SAdminAttendanceReportDataDivision copyWith({
    int? id,
    String? name,
    int? classId,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return SAdminAttendanceReportDataDivision()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..classId = classId ?? this.classId
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}