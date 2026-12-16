import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/model_datas/examlist_entity.dart';

ExamlistEntity $ExamlistEntityFromJson(Map<String, dynamic> json) {
  final ExamlistEntity examlistEntity = ExamlistEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    examlistEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    examlistEntity.message = message;
  }
  final List<ExamlistData>? data = (json['data'] as List<dynamic>?)?.map(
          (e) => jsonConvert.convert<ExamlistData>(e) as ExamlistData).toList();
  if (data != null) {
    examlistEntity.data = data;
  }
  return examlistEntity;
}

Map<String, dynamic> $ExamlistEntityToJson(ExamlistEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.map((v) => v.toJson()).toList();
  return data;
}

extension ExamlistEntityExtension on ExamlistEntity {
  ExamlistEntity copyWith({
    bool? success,
    String? message,
    List<ExamlistData>? data,
  }) {
    return ExamlistEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data;
  }
}

ExamlistData $ExamlistDataFromJson(Map<String, dynamic> json) {
  final ExamlistData examlistData = ExamlistData();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    examlistData.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    examlistData.name = name;
  }
  final String? description = jsonConvert.convert<String>(json['description']);
  if (description != null) {
    examlistData.description = description;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    examlistData.classId = classId;
  }
  final int? divisionId = jsonConvert.convert<int>(json['division_id']);
  if (divisionId != null) {
    examlistData.divisionId = divisionId;
  }
  final int? studentId = jsonConvert.convert<int>(json['student_id']);
  if (studentId != null) {
    examlistData.studentId = studentId;
  }
  final int? teacherId = jsonConvert.convert<int>(json['teacher_id']);
  if (teacherId != null) {
    examlistData.teacherId = teacherId;
  }
  final int? totalMark = jsonConvert.convert<int>(json['total_mark']);
  if (totalMark != null) {
    examlistData.totalMark = totalMark;
  }
  final int? subjectId = jsonConvert.convert<int>(json['subject_id']);
  if (subjectId != null) {
    examlistData.subjectId = subjectId;
  }
  final String? conductDate = jsonConvert.convert<String>(json['conduct_date']);
  if (conductDate != null) {
    examlistData.conductDate = conductDate;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    examlistData.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    examlistData.updatedAt = updatedAt;
  }
  final ExamlistDataSchoolClass? schoolClass = jsonConvert.convert<
      ExamlistDataSchoolClass>(json['school_class']);
  if (schoolClass != null) {
    examlistData.schoolClass = schoolClass;
  }
  final ExamlistDataDivision? division = jsonConvert.convert<
      ExamlistDataDivision>(json['division']);
  if (division != null) {
    examlistData.division = division;
  }
  return examlistData;
}

Map<String, dynamic> $ExamlistDataToJson(ExamlistData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['description'] = entity.description;
  data['class_id'] = entity.classId;
  data['division_id'] = entity.divisionId;
  data['student_id'] = entity.studentId;
  data['teacher_id'] = entity.teacherId;
  data['total_mark'] = entity.totalMark;
  data['subject_id'] = entity.subjectId;
  data['conduct_date'] = entity.conductDate;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  data['school_class'] = entity.schoolClass?.toJson();
  data['division'] = entity.division?.toJson();
  return data;
}

extension ExamlistDataExtension on ExamlistData {
  ExamlistData copyWith({
    int? id,
    String? name,
    String? description,
    int? classId,
    int? divisionId,
    int? studentId,
    int? teacherId,
    int? totalMark,
    int? subjectId,
    String? conductDate,
    String? createdAt,
    String? updatedAt,
    ExamlistDataSchoolClass? schoolClass,
    ExamlistDataDivision? division,
  }) {
    return ExamlistData()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..description = description ?? this.description
      ..classId = classId ?? this.classId
      ..divisionId = divisionId ?? this.divisionId
      ..studentId = studentId ?? this.studentId
      ..teacherId = teacherId ?? this.teacherId
      ..totalMark = totalMark ?? this.totalMark
      ..subjectId = subjectId ?? this.subjectId
      ..conductDate = conductDate ?? this.conductDate
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt
      ..schoolClass = schoolClass ?? this.schoolClass
      ..division = division ?? this.division;
  }
}

ExamlistDataSchoolClass $ExamlistDataSchoolClassFromJson(
    Map<String, dynamic> json) {
  final ExamlistDataSchoolClass examlistDataSchoolClass = ExamlistDataSchoolClass();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    examlistDataSchoolClass.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    examlistDataSchoolClass.name = name;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    examlistDataSchoolClass.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    examlistDataSchoolClass.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    examlistDataSchoolClass.updatedAt = updatedAt;
  }
  return examlistDataSchoolClass;
}

Map<String, dynamic> $ExamlistDataSchoolClassToJson(
    ExamlistDataSchoolClass entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension ExamlistDataSchoolClassExtension on ExamlistDataSchoolClass {
  ExamlistDataSchoolClass copyWith({
    int? id,
    String? name,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return ExamlistDataSchoolClass()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}

ExamlistDataDivision $ExamlistDataDivisionFromJson(Map<String, dynamic> json) {
  final ExamlistDataDivision examlistDataDivision = ExamlistDataDivision();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    examlistDataDivision.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    examlistDataDivision.name = name;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    examlistDataDivision.classId = classId;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    examlistDataDivision.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    examlistDataDivision.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    examlistDataDivision.updatedAt = updatedAt;
  }
  return examlistDataDivision;
}

Map<String, dynamic> $ExamlistDataDivisionToJson(ExamlistDataDivision entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['class_id'] = entity.classId;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension ExamlistDataDivisionExtension on ExamlistDataDivision {
  ExamlistDataDivision copyWith({
    int? id,
    String? name,
    int? classId,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return ExamlistDataDivision()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..classId = classId ?? this.classId
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}