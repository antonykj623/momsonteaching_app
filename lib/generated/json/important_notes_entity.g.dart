import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/model_datas/important_notes_entity.dart';

ImportantNotesEntity $ImportantNotesEntityFromJson(Map<String, dynamic> json) {
  final ImportantNotesEntity importantNotesEntity = ImportantNotesEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    importantNotesEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    importantNotesEntity.message = message;
  }
  final List<ImportantNotesData>? data = (json['data'] as List<dynamic>?)
      ?.map(
          (e) =>
      jsonConvert.convert<ImportantNotesData>(e) as ImportantNotesData)
      .toList();
  if (data != null) {
    importantNotesEntity.data = data;
  }
  return importantNotesEntity;
}

Map<String, dynamic> $ImportantNotesEntityToJson(ImportantNotesEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.map((v) => v.toJson()).toList();
  return data;
}

extension ImportantNotesEntityExtension on ImportantNotesEntity {
  ImportantNotesEntity copyWith({
    bool? success,
    String? message,
    List<ImportantNotesData>? data,
  }) {
    return ImportantNotesEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data;
  }
}

ImportantNotesData $ImportantNotesDataFromJson(Map<String, dynamic> json) {
  final ImportantNotesData importantNotesData = ImportantNotesData();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    importantNotesData.id = id;
  }
  final int? teacherId = jsonConvert.convert<int>(json['teacher_id']);
  if (teacherId != null) {
    importantNotesData.teacherId = teacherId;
  }
  final int? studentId = jsonConvert.convert<int>(json['student_id']);
  if (studentId != null) {
    importantNotesData.studentId = studentId;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    importantNotesData.classId = classId;
  }
  final int? divisionId = jsonConvert.convert<int>(json['division_id']);
  if (divisionId != null) {
    importantNotesData.divisionId = divisionId;
  }
  final String? title = jsonConvert.convert<String>(json['title']);
  if (title != null) {
    importantNotesData.title = title;
  }
  final String? description = jsonConvert.convert<String>(json['description']);
  if (description != null) {
    importantNotesData.description = description;
  }
  final String? files = jsonConvert.convert<String>(json['files']);
  if (files != null) {
    importantNotesData.files = files;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    importantNotesData.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    importantNotesData.updatedAt = updatedAt;
  }
  final ImportantNotesDataSchoolClass? schoolClass = jsonConvert.convert<
      ImportantNotesDataSchoolClass>(json['school_class']);
  if (schoolClass != null) {
    importantNotesData.schoolClass = schoolClass;
  }
  final ImportantNotesDataDivision? division = jsonConvert.convert<
      ImportantNotesDataDivision>(json['division']);
  if (division != null) {
    importantNotesData.division = division;
  }
  return importantNotesData;
}

Map<String, dynamic> $ImportantNotesDataToJson(ImportantNotesData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['teacher_id'] = entity.teacherId;
  data['student_id'] = entity.studentId;
  data['class_id'] = entity.classId;
  data['division_id'] = entity.divisionId;
  data['title'] = entity.title;
  data['description'] = entity.description;
  data['files'] = entity.files;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  data['school_class'] = entity.schoolClass?.toJson();
  data['division'] = entity.division?.toJson();
  return data;
}

extension ImportantNotesDataExtension on ImportantNotesData {
  ImportantNotesData copyWith({
    int? id,
    int? teacherId,
    int? studentId,
    int? classId,
    int? divisionId,
    String? title,
    String? description,
    String? files,
    String? createdAt,
    String? updatedAt,
    ImportantNotesDataSchoolClass? schoolClass,
    ImportantNotesDataDivision? division,
  }) {
    return ImportantNotesData()
      ..id = id ?? this.id
      ..teacherId = teacherId ?? this.teacherId
      ..studentId = studentId ?? this.studentId
      ..classId = classId ?? this.classId
      ..divisionId = divisionId ?? this.divisionId
      ..title = title ?? this.title
      ..description = description ?? this.description
      ..files = files ?? this.files
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt
      ..schoolClass = schoolClass ?? this.schoolClass
      ..division = division ?? this.division;
  }
}

ImportantNotesDataSchoolClass $ImportantNotesDataSchoolClassFromJson(
    Map<String, dynamic> json) {
  final ImportantNotesDataSchoolClass importantNotesDataSchoolClass = ImportantNotesDataSchoolClass();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    importantNotesDataSchoolClass.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    importantNotesDataSchoolClass.name = name;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    importantNotesDataSchoolClass.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    importantNotesDataSchoolClass.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    importantNotesDataSchoolClass.updatedAt = updatedAt;
  }
  return importantNotesDataSchoolClass;
}

Map<String, dynamic> $ImportantNotesDataSchoolClassToJson(
    ImportantNotesDataSchoolClass entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension ImportantNotesDataSchoolClassExtension on ImportantNotesDataSchoolClass {
  ImportantNotesDataSchoolClass copyWith({
    int? id,
    String? name,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return ImportantNotesDataSchoolClass()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}

ImportantNotesDataDivision $ImportantNotesDataDivisionFromJson(
    Map<String, dynamic> json) {
  final ImportantNotesDataDivision importantNotesDataDivision = ImportantNotesDataDivision();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    importantNotesDataDivision.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    importantNotesDataDivision.name = name;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    importantNotesDataDivision.classId = classId;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    importantNotesDataDivision.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    importantNotesDataDivision.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    importantNotesDataDivision.updatedAt = updatedAt;
  }
  return importantNotesDataDivision;
}

Map<String, dynamic> $ImportantNotesDataDivisionToJson(
    ImportantNotesDataDivision entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['class_id'] = entity.classId;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension ImportantNotesDataDivisionExtension on ImportantNotesDataDivision {
  ImportantNotesDataDivision copyWith({
    int? id,
    String? name,
    int? classId,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return ImportantNotesDataDivision()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..classId = classId ?? this.classId
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}