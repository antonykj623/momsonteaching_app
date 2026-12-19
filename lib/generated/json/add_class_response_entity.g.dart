import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/admin_model/add_class_response_entity.dart';

AddClassResponseEntity $AddClassResponseEntityFromJson(
    Map<String, dynamic> json) {
  final AddClassResponseEntity addClassResponseEntity = AddClassResponseEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    addClassResponseEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    addClassResponseEntity.message = message;
  }
  final AddClassResponseData? data = jsonConvert.convert<AddClassResponseData>(
      json['data']);
  if (data != null) {
    addClassResponseEntity.data = data;
  }
  return addClassResponseEntity;
}

Map<String, dynamic> $AddClassResponseEntityToJson(
    AddClassResponseEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.toJson();
  return data;
}

extension AddClassResponseEntityExtension on AddClassResponseEntity {
  AddClassResponseEntity copyWith({
    bool? success,
    String? message,
    AddClassResponseData? data,
  }) {
    return AddClassResponseEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data;
  }
}

AddClassResponseData $AddClassResponseDataFromJson(Map<String, dynamic> json) {
  final AddClassResponseData addClassResponseData = AddClassResponseData();
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    addClassResponseData.name = name;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    addClassResponseData.status = status;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    addClassResponseData.updatedAt = updatedAt;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    addClassResponseData.createdAt = createdAt;
  }
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    addClassResponseData.id = id;
  }
  return addClassResponseData;
}

Map<String, dynamic> $AddClassResponseDataToJson(AddClassResponseData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['name'] = entity.name;
  data['status'] = entity.status;
  data['updated_at'] = entity.updatedAt;
  data['created_at'] = entity.createdAt;
  data['id'] = entity.id;
  return data;
}

extension AddClassResponseDataExtension on AddClassResponseData {
  AddClassResponseData copyWith({
    String? name,
    int? status,
    String? updatedAt,
    String? createdAt,
    int? id,
  }) {
    return AddClassResponseData()
      ..name = name ?? this.name
      ..status = status ?? this.status
      ..updatedAt = updatedAt ?? this.updatedAt
      ..createdAt = createdAt ?? this.createdAt
      ..id = id ?? this.id;
  }
}