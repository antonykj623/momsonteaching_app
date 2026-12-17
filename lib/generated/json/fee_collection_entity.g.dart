import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/model_datas/fee_collection_entity.dart';

FeeCollectionEntity $FeeCollectionEntityFromJson(Map<String, dynamic> json) {
  final FeeCollectionEntity feeCollectionEntity = FeeCollectionEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    feeCollectionEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    feeCollectionEntity.message = message;
  }
  final List<FeeCollectionData>? data = (json['data'] as List<dynamic>?)
      ?.map(
          (e) => jsonConvert.convert<FeeCollectionData>(e) as FeeCollectionData)
      .toList();
  if (data != null) {
    feeCollectionEntity.data = data;
  }
  return feeCollectionEntity;
}

Map<String, dynamic> $FeeCollectionEntityToJson(FeeCollectionEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.map((v) => v.toJson()).toList();
  return data;
}

extension FeeCollectionEntityExtension on FeeCollectionEntity {
  FeeCollectionEntity copyWith({
    bool? success,
    String? message,
    List<FeeCollectionData>? data,
  }) {
    return FeeCollectionEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data;
  }
}

FeeCollectionData $FeeCollectionDataFromJson(Map<String, dynamic> json) {
  final FeeCollectionData feeCollectionData = FeeCollectionData();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    feeCollectionData.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    feeCollectionData.name = name;
  }
  final String? description = jsonConvert.convert<String>(json['description']);
  if (description != null) {
    feeCollectionData.description = description;
  }
  final int? parentId = jsonConvert.convert<int>(json['parent_id']);
  if (parentId != null) {
    feeCollectionData.parentId = parentId;
  }
  final int? studentId = jsonConvert.convert<int>(json['student_id']);
  if (studentId != null) {
    feeCollectionData.studentId = studentId;
  }
  final int? amount = jsonConvert.convert<int>(json['amount']);
  if (amount != null) {
    feeCollectionData.amount = amount;
  }
  final int? paidStatus = jsonConvert.convert<int>(json['paid_status']);
  if (paidStatus != null) {
    feeCollectionData.paidStatus = paidStatus;
  }
  final int? verifiedStatus = jsonConvert.convert<int>(json['verified_status']);
  if (verifiedStatus != null) {
    feeCollectionData.verifiedStatus = verifiedStatus;
  }
  final String? remarks = jsonConvert.convert<String>(json['remarks']);
  if (remarks != null) {
    feeCollectionData.remarks = remarks;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    feeCollectionData.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    feeCollectionData.updatedAt = updatedAt;
  }
  final FeeCollectionDataStudent? student = jsonConvert.convert<
      FeeCollectionDataStudent>(json['student']);
  if (student != null) {
    feeCollectionData.student = student;
  }
  final FeeCollectionDataParentUser? parentUser = jsonConvert.convert<
      FeeCollectionDataParentUser>(json['parent_user']);
  if (parentUser != null) {
    feeCollectionData.parentUser = parentUser;
  }
  return feeCollectionData;
}

Map<String, dynamic> $FeeCollectionDataToJson(FeeCollectionData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['description'] = entity.description;
  data['parent_id'] = entity.parentId;
  data['student_id'] = entity.studentId;
  data['amount'] = entity.amount;
  data['paid_status'] = entity.paidStatus;
  data['verified_status'] = entity.verifiedStatus;
  data['remarks'] = entity.remarks;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  data['student'] = entity.student?.toJson();
  data['parent_user'] = entity.parentUser?.toJson();
  return data;
}

extension FeeCollectionDataExtension on FeeCollectionData {
  FeeCollectionData copyWith({
    int? id,
    String? name,
    String? description,
    int? parentId,
    int? studentId,
    int? amount,
    int? paidStatus,
    int? verifiedStatus,
    String? remarks,
    String? createdAt,
    String? updatedAt,
    FeeCollectionDataStudent? student,
    FeeCollectionDataParentUser? parentUser,
  }) {
    return FeeCollectionData()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..description = description ?? this.description
      ..parentId = parentId ?? this.parentId
      ..studentId = studentId ?? this.studentId
      ..amount = amount ?? this.amount
      ..paidStatus = paidStatus ?? this.paidStatus
      ..verifiedStatus = verifiedStatus ?? this.verifiedStatus
      ..remarks = remarks ?? this.remarks
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt
      ..student = student ?? this.student
      ..parentUser = parentUser ?? this.parentUser;
  }
}

FeeCollectionDataStudent $FeeCollectionDataStudentFromJson(
    Map<String, dynamic> json) {
  final FeeCollectionDataStudent feeCollectionDataStudent = FeeCollectionDataStudent();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    feeCollectionDataStudent.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    feeCollectionDataStudent.name = name;
  }
  final int? classId = jsonConvert.convert<int>(json['class']);
  if (classId != null) {
    feeCollectionDataStudent.classId = classId;
  }
  final int? division = jsonConvert.convert<int>(json['division']);
  if (division != null) {
    feeCollectionDataStudent.division = division;
  }
  final int? parentId = jsonConvert.convert<int>(json['parent_id']);
  if (parentId != null) {
    feeCollectionDataStudent.parentId = parentId;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    feeCollectionDataStudent.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    feeCollectionDataStudent.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    feeCollectionDataStudent.updatedAt = updatedAt;
  }
  return feeCollectionDataStudent;
}

Map<String, dynamic> $FeeCollectionDataStudentToJson(
    FeeCollectionDataStudent entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['class'] = entity.classId;
  data['division'] = entity.division;
  data['parent_id'] = entity.parentId;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension FeeCollectionDataStudentExtension on FeeCollectionDataStudent {
  FeeCollectionDataStudent copyWith({
    int? id,
    String? name,
    int? classId,
    int? division,
    int? parentId,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return FeeCollectionDataStudent()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..classId = classId ?? this.classId
      ..division = division ?? this.division
      ..parentId = parentId ?? this.parentId
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}

FeeCollectionDataParentUser $FeeCollectionDataParentUserFromJson(
    Map<String, dynamic> json) {
  final FeeCollectionDataParentUser feeCollectionDataParentUser = FeeCollectionDataParentUser();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    feeCollectionDataParentUser.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    feeCollectionDataParentUser.name = name;
  }
  final String? email = jsonConvert.convert<String>(json['email']);
  if (email != null) {
    feeCollectionDataParentUser.email = email;
  }
  final String? mobile = jsonConvert.convert<String>(json['mobile']);
  if (mobile != null) {
    feeCollectionDataParentUser.mobile = mobile;
  }
  final int? userType = jsonConvert.convert<int>(json['user_type']);
  if (userType != null) {
    feeCollectionDataParentUser.userType = userType;
  }
  final String? emailVerifiedAt = jsonConvert.convert<String>(
      json['email_verified_at']);
  if (emailVerifiedAt != null) {
    feeCollectionDataParentUser.emailVerifiedAt = emailVerifiedAt;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    feeCollectionDataParentUser.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    feeCollectionDataParentUser.updatedAt = updatedAt;
  }
  return feeCollectionDataParentUser;
}

Map<String, dynamic> $FeeCollectionDataParentUserToJson(
    FeeCollectionDataParentUser entity) {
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

extension FeeCollectionDataParentUserExtension on FeeCollectionDataParentUser {
  FeeCollectionDataParentUser copyWith({
    int? id,
    String? name,
    String? email,
    String? mobile,
    int? userType,
    String? emailVerifiedAt,
    String? createdAt,
    String? updatedAt,
  }) {
    return FeeCollectionDataParentUser()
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