import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/admin_model/class_models_entity.dart';

ClassModelsEntity $ClassModelsEntityFromJson(Map<String, dynamic> json) {
  final ClassModelsEntity classModelsEntity = ClassModelsEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    classModelsEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    classModelsEntity.message = message;
  }
  final List<ClassModelsData>? data = (json['data'] as List<dynamic>?)
      ?.map(
          (e) => jsonConvert.convert<ClassModelsData>(e) as ClassModelsData)
      .toList();
  if (data != null) {
    classModelsEntity.data = data;
  }
  return classModelsEntity;
}

Map<String, dynamic> $ClassModelsEntityToJson(ClassModelsEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.map((v) => v.toJson()).toList();
  return data;
}

extension ClassModelsEntityExtension on ClassModelsEntity {
  ClassModelsEntity copyWith({
    bool? success,
    String? message,
    List<ClassModelsData>? data,
  }) {
    return ClassModelsEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data;
  }
}

ClassModelsData $ClassModelsDataFromJson(Map<String, dynamic> json) {
  final ClassModelsData classModelsData = ClassModelsData();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    classModelsData.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    classModelsData.name = name;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    classModelsData.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    classModelsData.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    classModelsData.updatedAt = updatedAt;
  }
  return classModelsData;
}

Map<String, dynamic> $ClassModelsDataToJson(ClassModelsData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension ClassModelsDataExtension on ClassModelsData {
  ClassModelsData copyWith({
    int? id,
    String? name,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return ClassModelsData()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}