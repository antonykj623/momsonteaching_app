import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/model_datas/classmeeting_entity.dart';

ClassmeetingEntity $ClassmeetingEntityFromJson(Map<String, dynamic> json) {
  final ClassmeetingEntity classmeetingEntity = ClassmeetingEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    classmeetingEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    classmeetingEntity.message = message;
  }
  final List<ClassmeetingData>? data = (json['data'] as List<dynamic>?)
      ?.map(
          (e) => jsonConvert.convert<ClassmeetingData>(e) as ClassmeetingData)
      .toList();
  if (data != null) {
    classmeetingEntity.data = data;
  }
  return classmeetingEntity;
}

Map<String, dynamic> $ClassmeetingEntityToJson(ClassmeetingEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.map((v) => v.toJson()).toList();
  return data;
}

extension ClassmeetingEntityExtension on ClassmeetingEntity {
  ClassmeetingEntity copyWith({
    bool? success,
    String? message,
    List<ClassmeetingData>? data,
  }) {
    return ClassmeetingEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data;
  }
}

ClassmeetingData $ClassmeetingDataFromJson(Map<String, dynamic> json) {
  final ClassmeetingData classmeetingData = ClassmeetingData();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    classmeetingData.id = id;
  }
  final int? studentId = jsonConvert.convert<int>(json['student_id']);
  if (studentId != null) {
    classmeetingData.studentId = studentId;
  }
  final int? teacherId = jsonConvert.convert<int>(json['teacher_id']);
  if (teacherId != null) {
    classmeetingData.teacherId = teacherId;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    classmeetingData.classId = classId;
  }
  final int? divisionId = jsonConvert.convert<int>(json['division_id']);
  if (divisionId != null) {
    classmeetingData.divisionId = divisionId;
  }
  final String? title = jsonConvert.convert<String>(json['title']);
  if (title != null) {
    classmeetingData.title = title;
  }
  final String? description = jsonConvert.convert<String>(json['description']);
  if (description != null) {
    classmeetingData.description = description;
  }
  final String? meetingLink = jsonConvert.convert<String>(json['meeting_link']);
  if (meetingLink != null) {
    classmeetingData.meetingLink = meetingLink;
  }
  final String? startingTime = jsonConvert.convert<String>(
      json['starting_time']);
  if (startingTime != null) {
    classmeetingData.startingTime = startingTime;
  }
  final String? endingTime = jsonConvert.convert<String>(json['ending_time']);
  if (endingTime != null) {
    classmeetingData.endingTime = endingTime;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    classmeetingData.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    classmeetingData.updatedAt = updatedAt;
  }
  final ClassmeetingDataSchoolClass? schoolClass = jsonConvert.convert<
      ClassmeetingDataSchoolClass>(json['school_class']);
  if (schoolClass != null) {
    classmeetingData.schoolClass = schoolClass;
  }
  final ClassmeetingDataDivision? division = jsonConvert.convert<
      ClassmeetingDataDivision>(json['division']);
  if (division != null) {
    classmeetingData.division = division;
  }
  return classmeetingData;
}

Map<String, dynamic> $ClassmeetingDataToJson(ClassmeetingData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['student_id'] = entity.studentId;
  data['teacher_id'] = entity.teacherId;
  data['class_id'] = entity.classId;
  data['division_id'] = entity.divisionId;
  data['title'] = entity.title;
  data['description'] = entity.description;
  data['meeting_link'] = entity.meetingLink;
  data['starting_time'] = entity.startingTime;
  data['ending_time'] = entity.endingTime;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  data['school_class'] = entity.schoolClass?.toJson();
  data['division'] = entity.division?.toJson();
  return data;
}

extension ClassmeetingDataExtension on ClassmeetingData {
  ClassmeetingData copyWith({
    int? id,
    int? studentId,
    int? teacherId,
    int? classId,
    int? divisionId,
    String? title,
    String? description,
    String? meetingLink,
    String? startingTime,
    String? endingTime,
    String? createdAt,
    String? updatedAt,
    ClassmeetingDataSchoolClass? schoolClass,
    ClassmeetingDataDivision? division,
  }) {
    return ClassmeetingData()
      ..id = id ?? this.id
      ..studentId = studentId ?? this.studentId
      ..teacherId = teacherId ?? this.teacherId
      ..classId = classId ?? this.classId
      ..divisionId = divisionId ?? this.divisionId
      ..title = title ?? this.title
      ..description = description ?? this.description
      ..meetingLink = meetingLink ?? this.meetingLink
      ..startingTime = startingTime ?? this.startingTime
      ..endingTime = endingTime ?? this.endingTime
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt
      ..schoolClass = schoolClass ?? this.schoolClass
      ..division = division ?? this.division;
  }
}

ClassmeetingDataSchoolClass $ClassmeetingDataSchoolClassFromJson(
    Map<String, dynamic> json) {
  final ClassmeetingDataSchoolClass classmeetingDataSchoolClass = ClassmeetingDataSchoolClass();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    classmeetingDataSchoolClass.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    classmeetingDataSchoolClass.name = name;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    classmeetingDataSchoolClass.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    classmeetingDataSchoolClass.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    classmeetingDataSchoolClass.updatedAt = updatedAt;
  }
  return classmeetingDataSchoolClass;
}

Map<String, dynamic> $ClassmeetingDataSchoolClassToJson(
    ClassmeetingDataSchoolClass entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension ClassmeetingDataSchoolClassExtension on ClassmeetingDataSchoolClass {
  ClassmeetingDataSchoolClass copyWith({
    int? id,
    String? name,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return ClassmeetingDataSchoolClass()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}

ClassmeetingDataDivision $ClassmeetingDataDivisionFromJson(
    Map<String, dynamic> json) {
  final ClassmeetingDataDivision classmeetingDataDivision = ClassmeetingDataDivision();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    classmeetingDataDivision.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    classmeetingDataDivision.name = name;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    classmeetingDataDivision.classId = classId;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    classmeetingDataDivision.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    classmeetingDataDivision.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    classmeetingDataDivision.updatedAt = updatedAt;
  }
  return classmeetingDataDivision;
}

Map<String, dynamic> $ClassmeetingDataDivisionToJson(
    ClassmeetingDataDivision entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['class_id'] = entity.classId;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension ClassmeetingDataDivisionExtension on ClassmeetingDataDivision {
  ClassmeetingDataDivision copyWith({
    int? id,
    String? name,
    int? classId,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return ClassmeetingDataDivision()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..classId = classId ?? this.classId
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}