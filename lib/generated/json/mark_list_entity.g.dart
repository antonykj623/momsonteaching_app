import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/model_datas/mark_list_entity.dart';

MarkListEntity $MarkListEntityFromJson(Map<String, dynamic> json) {
  final MarkListEntity markListEntity = MarkListEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    markListEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    markListEntity.message = message;
  }
  final List<MarkListData>? data = (json['data'] as List<dynamic>?)?.map(
          (e) => jsonConvert.convert<MarkListData>(e) as MarkListData).toList();
  if (data != null) {
    markListEntity.data = data;
  }
  return markListEntity;
}

Map<String, dynamic> $MarkListEntityToJson(MarkListEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.map((v) => v.toJson()).toList();
  return data;
}

extension MarkListEntityExtension on MarkListEntity {
  MarkListEntity copyWith({
    bool? success,
    String? message,
    List<MarkListData>? data,
  }) {
    return MarkListEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data;
  }
}

MarkListData $MarkListDataFromJson(Map<String, dynamic> json) {
  final MarkListData markListData = MarkListData();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    markListData.id = id;
  }
  final int? teacherId = jsonConvert.convert<int>(json['teacher_id']);
  if (teacherId != null) {
    markListData.teacherId = teacherId;
  }
  final int? examId = jsonConvert.convert<int>(json['exam_id']);
  if (examId != null) {
    markListData.examId = examId;
  }
  final int? studentId = jsonConvert.convert<int>(json['student_id']);
  if (studentId != null) {
    markListData.studentId = studentId;
  }
  final double? givenMark = jsonConvert.convert<double>(json['given_mark']);
  if (givenMark != null) {
    markListData.givenMark = givenMark;
  }
  final String? remarks = jsonConvert.convert<String>(json['remarks']);
  if (remarks != null) {
    markListData.remarks = remarks;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    markListData.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    markListData.updatedAt = updatedAt;
  }
  return markListData;
}

Map<String, dynamic> $MarkListDataToJson(MarkListData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['teacher_id'] = entity.teacherId;
  data['exam_id'] = entity.examId;
  data['student_id'] = entity.studentId;
  data['given_mark'] = entity.givenMark;
  data['remarks'] = entity.remarks;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension MarkListDataExtension on MarkListData {
  MarkListData copyWith({
    int? id,
    int? teacherId,
    int? examId,
    int? studentId,
    double? givenMark,
    String? remarks,
    String? createdAt,
    String? updatedAt,
  }) {
    return MarkListData()
      ..id = id ?? this.id
      ..teacherId = teacherId ?? this.teacherId
      ..examId = examId ?? this.examId
      ..studentId = studentId ?? this.studentId
      ..givenMark = givenMark ?? this.givenMark
      ..remarks = remarks ?? this.remarks
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}