import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/model_datas/studentdata_entity.dart';

StudentdataEntity $StudentdataEntityFromJson(Map<String, dynamic> json) {
  final StudentdataEntity studentdataEntity = StudentdataEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    studentdataEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    studentdataEntity.message = message;
  }
  final List<StudentdataData>? data = (json['data'] as List<dynamic>?)
      ?.map(
          (e) => jsonConvert.convert<StudentdataData>(e) as StudentdataData)
      .toList();
  if (data != null) {
    studentdataEntity.data = data;
  }
  return studentdataEntity;
}

Map<String, dynamic> $StudentdataEntityToJson(StudentdataEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.map((v) => v.toJson()).toList();
  return data;
}

extension StudentdataEntityExtension on StudentdataEntity {
  StudentdataEntity copyWith({
    bool? success,
    String? message,
    List<StudentdataData>? data,
  }) {
    return StudentdataEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data;
  }
}

StudentdataData $StudentdataDataFromJson(Map<String, dynamic> json) {
  final StudentdataData studentdataData = StudentdataData();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    studentdataData.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    studentdataData.name = name;
  }
  final int? classid = jsonConvert.convert<int>(json['class']);
  if (classid != null) {
    studentdataData.classid = classid;
  }
  final int? division = jsonConvert.convert<int>(json['division']);
  if (division != null) {
    studentdataData.division = division;
  }
  final int? parentId = jsonConvert.convert<int>(json['parent_id']);
  if (parentId != null) {
    studentdataData.parentId = parentId;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    studentdataData.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    studentdataData.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    studentdataData.updatedAt = updatedAt;
  }
  final StudentdataDataSchoolClass? schoolClass = jsonConvert.convert<
      StudentdataDataSchoolClass>(json['school_class']);
  if (schoolClass != null) {
    studentdataData.schoolClass = schoolClass;
  }
  final StudentdataDataDivisionInfo? divisionInfo = jsonConvert.convert<
      StudentdataDataDivisionInfo>(json['division_info']);
  if (divisionInfo != null) {
    studentdataData.divisionInfo = divisionInfo;
  }
  final StudentdataDataParentUser? parentUser = jsonConvert.convert<
      StudentdataDataParentUser>(json['parent_user']);
  if (parentUser != null) {
    studentdataData.parentUser = parentUser;
  }
  return studentdataData;
}

Map<String, dynamic> $StudentdataDataToJson(StudentdataData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['class'] = entity.classid;
  data['division'] = entity.division;
  data['parent_id'] = entity.parentId;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  data['school_class'] = entity.schoolClass?.toJson();
  data['division_info'] = entity.divisionInfo?.toJson();
  data['parent_user'] = entity.parentUser?.toJson();
  return data;
}

extension StudentdataDataExtension on StudentdataData {
  StudentdataData copyWith({
    int? id,
    String? name,
    int? classid,
    int? division,
    int? parentId,
    int? status,
    String? createdAt,
    String? updatedAt,
    StudentdataDataSchoolClass? schoolClass,
    StudentdataDataDivisionInfo? divisionInfo,
    StudentdataDataParentUser? parentUser,
  }) {
    return StudentdataData()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..classid = classid ?? this.classid
      ..division = division ?? this.division
      ..parentId = parentId ?? this.parentId
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt
      ..schoolClass = schoolClass ?? this.schoolClass
      ..divisionInfo = divisionInfo ?? this.divisionInfo
      ..parentUser = parentUser ?? this.parentUser;
  }
}

StudentdataDataSchoolClass $StudentdataDataSchoolClassFromJson(
    Map<String, dynamic> json) {
  final StudentdataDataSchoolClass studentdataDataSchoolClass = StudentdataDataSchoolClass();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    studentdataDataSchoolClass.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    studentdataDataSchoolClass.name = name;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    studentdataDataSchoolClass.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    studentdataDataSchoolClass.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    studentdataDataSchoolClass.updatedAt = updatedAt;
  }
  return studentdataDataSchoolClass;
}

Map<String, dynamic> $StudentdataDataSchoolClassToJson(
    StudentdataDataSchoolClass entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension StudentdataDataSchoolClassExtension on StudentdataDataSchoolClass {
  StudentdataDataSchoolClass copyWith({
    int? id,
    String? name,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return StudentdataDataSchoolClass()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}

StudentdataDataDivisionInfo $StudentdataDataDivisionInfoFromJson(
    Map<String, dynamic> json) {
  final StudentdataDataDivisionInfo studentdataDataDivisionInfo = StudentdataDataDivisionInfo();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    studentdataDataDivisionInfo.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    studentdataDataDivisionInfo.name = name;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    studentdataDataDivisionInfo.classId = classId;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    studentdataDataDivisionInfo.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    studentdataDataDivisionInfo.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    studentdataDataDivisionInfo.updatedAt = updatedAt;
  }
  return studentdataDataDivisionInfo;
}

Map<String, dynamic> $StudentdataDataDivisionInfoToJson(
    StudentdataDataDivisionInfo entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['class_id'] = entity.classId;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension StudentdataDataDivisionInfoExtension on StudentdataDataDivisionInfo {
  StudentdataDataDivisionInfo copyWith({
    int? id,
    String? name,
    int? classId,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return StudentdataDataDivisionInfo()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..classId = classId ?? this.classId
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}

StudentdataDataParentUser $StudentdataDataParentUserFromJson(
    Map<String, dynamic> json) {
  final StudentdataDataParentUser studentdataDataParentUser = StudentdataDataParentUser();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    studentdataDataParentUser.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    studentdataDataParentUser.name = name;
  }
  final String? email = jsonConvert.convert<String>(json['email']);
  if (email != null) {
    studentdataDataParentUser.email = email;
  }
  final String? mobile = jsonConvert.convert<String>(json['mobile']);
  if (mobile != null) {
    studentdataDataParentUser.mobile = mobile;
  }
  final int? userType = jsonConvert.convert<int>(json['user_type']);
  if (userType != null) {
    studentdataDataParentUser.userType = userType;
  }
  final String? emailVerifiedAt = jsonConvert.convert<String>(
      json['email_verified_at']);
  if (emailVerifiedAt != null) {
    studentdataDataParentUser.emailVerifiedAt = emailVerifiedAt;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    studentdataDataParentUser.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    studentdataDataParentUser.updatedAt = updatedAt;
  }
  return studentdataDataParentUser;
}

Map<String, dynamic> $StudentdataDataParentUserToJson(
    StudentdataDataParentUser entity) {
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

extension StudentdataDataParentUserExtension on StudentdataDataParentUser {
  StudentdataDataParentUser copyWith({
    int? id,
    String? name,
    String? email,
    String? mobile,
    int? userType,
    String? emailVerifiedAt,
    String? createdAt,
    String? updatedAt,
  }) {
    return StudentdataDataParentUser()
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