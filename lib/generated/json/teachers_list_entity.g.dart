import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/super_admin_model/teachers_list_entity.dart';

TeachersListEntity $TeachersListEntityFromJson(Map<String, dynamic> json) {
  final TeachersListEntity teachersListEntity = TeachersListEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    teachersListEntity.success = success;
  }
  final String? token = jsonConvert.convert<String>(json['token']);
  if (token != null) {
    teachersListEntity.token = token;
  }
  final List<TeachersListData>? data = (json['data'] as List<dynamic>?)
      ?.map(
          (e) => jsonConvert.convert<TeachersListData>(e) as TeachersListData)
      .toList();
  if (data != null) {
    teachersListEntity.data = data;
  }
  return teachersListEntity;
}

Map<String, dynamic> $TeachersListEntityToJson(TeachersListEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['token'] = entity.token;
  data['data'] = entity.data?.map((v) => v.toJson()).toList();
  return data;
}

extension TeachersListEntityExtension on TeachersListEntity {
  TeachersListEntity copyWith({
    bool? success,
    String? token,
    List<TeachersListData>? data,
  }) {
    return TeachersListEntity()
      ..success = success ?? this.success
      ..token = token ?? this.token
      ..data = data ?? this.data;
  }
}

TeachersListData $TeachersListDataFromJson(Map<String, dynamic> json) {
  final TeachersListData teachersListData = TeachersListData();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    teachersListData.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    teachersListData.name = name;
  }
  final String? email = jsonConvert.convert<String>(json['email']);
  if (email != null) {
    teachersListData.email = email;
  }
  final String? mobile = jsonConvert.convert<String>(json['mobile']);
  if (mobile != null) {
    teachersListData.mobile = mobile;
  }
  final int? userType = jsonConvert.convert<int>(json['user_type']);
  if (userType != null) {
    teachersListData.userType = userType;
  }
  final String? emailVerifiedAt = jsonConvert.convert<String>(
      json['email_verified_at']);
  if (emailVerifiedAt != null) {
    teachersListData.emailVerifiedAt = emailVerifiedAt;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    teachersListData.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    teachersListData.updatedAt = updatedAt;
  }
  return teachersListData;
}

Map<String, dynamic> $TeachersListDataToJson(TeachersListData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['email'] = entity.email;
  data['mobile'] = entity.mobile;
  data['user_type'] = entity.userType;
  data['email_verified_at'] = entity.emailVerifiedAt;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension TeachersListDataExtension on TeachersListData {
  TeachersListData copyWith({
    int? id,
    String? name,
    String? email,
    String? mobile,
    int? userType,
    String? emailVerifiedAt,
    String? createdAt,
    String? updatedAt,
  }) {
    return TeachersListData()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..email = email ?? this.email
      ..mobile = mobile ?? this.mobile
      ..userType = userType ?? this.userType
      ..emailVerifiedAt = emailVerifiedAt ?? this.emailVerifiedAt
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}