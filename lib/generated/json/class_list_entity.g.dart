import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/super_admin_model/class_list_entity.dart';

ClassListEntity $ClassListEntityFromJson(Map<String, dynamic> json) {
  final ClassListEntity classListEntity = ClassListEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    classListEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    classListEntity.message = message;
  }
  final List<ClassListData>? data = (json['data'] as List<dynamic>?)
      ?.map(
          (e) => jsonConvert.convert<ClassListData>(e) as ClassListData)
      .toList();
  if (data != null) {
    classListEntity.data = data;
  }
  return classListEntity;
}

Map<String, dynamic> $ClassListEntityToJson(ClassListEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.map((v) => v.toJson()).toList();
  return data;
}

extension ClassListEntityExtension on ClassListEntity {
  ClassListEntity copyWith({
    bool? success,
    String? message,
    List<ClassListData>? data,
  }) {
    return ClassListEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data;
  }
}

ClassListData $ClassListDataFromJson(Map<String, dynamic> json) {
  final ClassListData classListData = ClassListData();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    classListData.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    classListData.name = name;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    classListData.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    classListData.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    classListData.updatedAt = updatedAt;
  }
  return classListData;
}

Map<String, dynamic> $ClassListDataToJson(ClassListData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension ClassListDataExtension on ClassListData {
  ClassListData copyWith({
    int? id,
    String? name,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return ClassListData()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}