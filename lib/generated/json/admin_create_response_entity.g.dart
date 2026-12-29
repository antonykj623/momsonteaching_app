import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/super_admin_model/admin_create_response_entity.dart';

AdminCreateResponseEntity $AdminCreateResponseEntityFromJson(
    Map<String, dynamic> json) {
  final AdminCreateResponseEntity adminCreateResponseEntity = AdminCreateResponseEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    adminCreateResponseEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    adminCreateResponseEntity.message = message;
  }
  final AdminCreateResponseData? data = jsonConvert.convert<
      AdminCreateResponseData>(json['data']);
  if (data != null) {
    adminCreateResponseEntity.data = data;
  }
  final String? createdByToken = jsonConvert.convert<String>(
      json['created_by_token']);
  if (createdByToken != null) {
    adminCreateResponseEntity.createdByToken = createdByToken;
  }
  return adminCreateResponseEntity;
}

Map<String, dynamic> $AdminCreateResponseEntityToJson(
    AdminCreateResponseEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.toJson();
  data['created_by_token'] = entity.createdByToken;
  return data;
}

extension AdminCreateResponseEntityExtension on AdminCreateResponseEntity {
  AdminCreateResponseEntity copyWith({
    bool? success,
    String? message,
    AdminCreateResponseData? data,
    String? createdByToken,
  }) {
    return AdminCreateResponseEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data
      ..createdByToken = createdByToken ?? this.createdByToken;
  }
}

AdminCreateResponseData $AdminCreateResponseDataFromJson(
    Map<String, dynamic> json) {
  final AdminCreateResponseData adminCreateResponseData = AdminCreateResponseData();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    adminCreateResponseData.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    adminCreateResponseData.name = name;
  }
  final String? email = jsonConvert.convert<String>(json['email']);
  if (email != null) {
    adminCreateResponseData.email = email;
  }
  final String? mobile = jsonConvert.convert<String>(json['mobile']);
  if (mobile != null) {
    adminCreateResponseData.mobile = mobile;
  }
  final String? userType = jsonConvert.convert<String>(json['user_type']);
  if (userType != null) {
    adminCreateResponseData.userType = userType;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    adminCreateResponseData.createdAt = createdAt;
  }
  return adminCreateResponseData;
}

Map<String, dynamic> $AdminCreateResponseDataToJson(
    AdminCreateResponseData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['email'] = entity.email;
  data['mobile'] = entity.mobile;
  data['user_type'] = entity.userType;
  data['created_at'] = entity.createdAt;
  return data;
}

extension AdminCreateResponseDataExtension on AdminCreateResponseData {
  AdminCreateResponseData copyWith({
    int? id,
    String? name,
    String? email,
    String? mobile,
    String? userType,
    String? createdAt,
  }) {
    return AdminCreateResponseData()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..email = email ?? this.email
      ..mobile = mobile ?? this.mobile
      ..userType = userType ?? this.userType
      ..createdAt = createdAt ?? this.createdAt;
  }
}