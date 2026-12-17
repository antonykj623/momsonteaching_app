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
  final String? year = jsonConvert.convert<String>(json['year']);
  if (year != null) {
    examlistData.year = year;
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
  data['year'] = entity.year;
  data['conduct_date'] = entity.conductDate;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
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
    String? year,
    String? conductDate,
    String? createdAt,
    String? updatedAt,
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
      ..year = year ?? this.year
      ..conductDate = conductDate ?? this.conductDate
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}