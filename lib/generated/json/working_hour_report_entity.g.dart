import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/super_admin_model/working_hour_report_entity.dart';

WorkingHourReportEntity $WorkingHourReportEntityFromJson(
    Map<String, dynamic> json) {
  final WorkingHourReportEntity workingHourReportEntity = WorkingHourReportEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    workingHourReportEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    workingHourReportEntity.message = message;
  }
  final List<WorkingHourReportData>? data = (json['data'] as List<dynamic>?)
      ?.map(
          (e) =>
      jsonConvert.convert<WorkingHourReportData>(e) as WorkingHourReportData)
      .toList();
  if (data != null) {
    workingHourReportEntity.data = data;
  }
  return workingHourReportEntity;
}

Map<String, dynamic> $WorkingHourReportEntityToJson(
    WorkingHourReportEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.map((v) => v.toJson()).toList();
  return data;
}

extension WorkingHourReportEntityExtension on WorkingHourReportEntity {
  WorkingHourReportEntity copyWith({
    bool? success,
    String? message,
    List<WorkingHourReportData>? data,
  }) {
    return WorkingHourReportEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data;
  }
}

WorkingHourReportData $WorkingHourReportDataFromJson(
    Map<String, dynamic> json) {
  final WorkingHourReportData workingHourReportData = WorkingHourReportData();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    workingHourReportData.id = id;
  }
  final int? teacherId = jsonConvert.convert<int>(json['teacher_id']);
  if (teacherId != null) {
    workingHourReportData.teacherId = teacherId;
  }
  final String? startTime = jsonConvert.convert<String>(json['start_time']);
  if (startTime != null) {
    workingHourReportData.startTime = startTime;
  }
  final String? endTime = jsonConvert.convert<String>(json['end_time']);
  if (endTime != null) {
    workingHourReportData.endTime = endTime;
  }
  final int? subjectId = jsonConvert.convert<int>(json['subject_id']);
  if (subjectId != null) {
    workingHourReportData.subjectId = subjectId;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    workingHourReportData.classId = classId;
  }
  final int? divisionId = jsonConvert.convert<int>(json['division_id']);
  if (divisionId != null) {
    workingHourReportData.divisionId = divisionId;
  }
  final int? studentId = jsonConvert.convert<int>(json['student_id']);
  if (studentId != null) {
    workingHourReportData.studentId = studentId;
  }
  final String? description = jsonConvert.convert<String>(json['description']);
  if (description != null) {
    workingHourReportData.description = description;
  }
  final String? remarks = jsonConvert.convert<String>(json['remarks']);
  if (remarks != null) {
    workingHourReportData.remarks = remarks;
  }
  final int? meetingId = jsonConvert.convert<int>(json['meeting_id']);
  if (meetingId != null) {
    workingHourReportData.meetingId = meetingId;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    workingHourReportData.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    workingHourReportData.updatedAt = updatedAt;
  }
  final WorkingHourReportDataSchoolClass? schoolClass = jsonConvert.convert<
      WorkingHourReportDataSchoolClass>(json['school_class']);
  if (schoolClass != null) {
    workingHourReportData.schoolClass = schoolClass;
  }
  final WorkingHourReportDataDivision? division = jsonConvert.convert<
      WorkingHourReportDataDivision>(json['division']);
  if (division != null) {
    workingHourReportData.division = division;
  }
  return workingHourReportData;
}

Map<String, dynamic> $WorkingHourReportDataToJson(
    WorkingHourReportData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['teacher_id'] = entity.teacherId;
  data['start_time'] = entity.startTime;
  data['end_time'] = entity.endTime;
  data['subject_id'] = entity.subjectId;
  data['class_id'] = entity.classId;
  data['division_id'] = entity.divisionId;
  data['student_id'] = entity.studentId;
  data['description'] = entity.description;
  data['remarks'] = entity.remarks;
  data['meeting_id'] = entity.meetingId;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  data['school_class'] = entity.schoolClass?.toJson();
  data['division'] = entity.division?.toJson();
  return data;
}

extension WorkingHourReportDataExtension on WorkingHourReportData {
  WorkingHourReportData copyWith({
    int? id,
    int? teacherId,
    String? startTime,
    String? endTime,
    int? subjectId,
    int? classId,
    int? divisionId,
    int? studentId,
    String? description,
    String? remarks,
    int? meetingId,
    String? createdAt,
    String? updatedAt,
    WorkingHourReportDataSchoolClass? schoolClass,
    WorkingHourReportDataDivision? division,
  }) {
    return WorkingHourReportData()
      ..id = id ?? this.id
      ..teacherId = teacherId ?? this.teacherId
      ..startTime = startTime ?? this.startTime
      ..endTime = endTime ?? this.endTime
      ..subjectId = subjectId ?? this.subjectId
      ..classId = classId ?? this.classId
      ..divisionId = divisionId ?? this.divisionId
      ..studentId = studentId ?? this.studentId
      ..description = description ?? this.description
      ..remarks = remarks ?? this.remarks
      ..meetingId = meetingId ?? this.meetingId
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt
      ..schoolClass = schoolClass ?? this.schoolClass
      ..division = division ?? this.division;
  }
}

WorkingHourReportDataSchoolClass $WorkingHourReportDataSchoolClassFromJson(
    Map<String, dynamic> json) {
  final WorkingHourReportDataSchoolClass workingHourReportDataSchoolClass = WorkingHourReportDataSchoolClass();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    workingHourReportDataSchoolClass.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    workingHourReportDataSchoolClass.name = name;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    workingHourReportDataSchoolClass.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    workingHourReportDataSchoolClass.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    workingHourReportDataSchoolClass.updatedAt = updatedAt;
  }
  return workingHourReportDataSchoolClass;
}

Map<String, dynamic> $WorkingHourReportDataSchoolClassToJson(
    WorkingHourReportDataSchoolClass entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension WorkingHourReportDataSchoolClassExtension on WorkingHourReportDataSchoolClass {
  WorkingHourReportDataSchoolClass copyWith({
    int? id,
    String? name,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return WorkingHourReportDataSchoolClass()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}

WorkingHourReportDataDivision $WorkingHourReportDataDivisionFromJson(
    Map<String, dynamic> json) {
  final WorkingHourReportDataDivision workingHourReportDataDivision = WorkingHourReportDataDivision();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    workingHourReportDataDivision.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    workingHourReportDataDivision.name = name;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    workingHourReportDataDivision.classId = classId;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    workingHourReportDataDivision.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    workingHourReportDataDivision.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    workingHourReportDataDivision.updatedAt = updatedAt;
  }
  return workingHourReportDataDivision;
}

Map<String, dynamic> $WorkingHourReportDataDivisionToJson(
    WorkingHourReportDataDivision entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['class_id'] = entity.classId;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension WorkingHourReportDataDivisionExtension on WorkingHourReportDataDivision {
  WorkingHourReportDataDivision copyWith({
    int? id,
    String? name,
    int? classId,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return WorkingHourReportDataDivision()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..classId = classId ?? this.classId
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}