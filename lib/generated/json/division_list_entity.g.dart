import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/super_admin_model/division_list_entity.dart';

DivisionListEntity $DivisionListEntityFromJson(Map<String, dynamic> json) {
  final DivisionListEntity divisionListEntity = DivisionListEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    divisionListEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    divisionListEntity.message = message;
  }
  final List<DivisionListData>? data = (json['data'] as List<dynamic>?)
      ?.map(
          (e) => jsonConvert.convert<DivisionListData>(e) as DivisionListData)
      .toList();
  if (data != null) {
    divisionListEntity.data = data;
  }
  return divisionListEntity;
}

Map<String, dynamic> $DivisionListEntityToJson(DivisionListEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.map((v) => v.toJson()).toList();
  return data;
}

extension DivisionListEntityExtension on DivisionListEntity {
  DivisionListEntity copyWith({
    bool? success,
    String? message,
    List<DivisionListData>? data,
  }) {
    return DivisionListEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data;
  }
}

DivisionListData $DivisionListDataFromJson(Map<String, dynamic> json) {
  final DivisionListData divisionListData = DivisionListData();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    divisionListData.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    divisionListData.name = name;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    divisionListData.classId = classId;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    divisionListData.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    divisionListData.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    divisionListData.updatedAt = updatedAt;
  }
  final DivisionListDataSchoolClass? schoolClass = jsonConvert.convert<
      DivisionListDataSchoolClass>(json['school_class']);
  if (schoolClass != null) {
    divisionListData.schoolClass = schoolClass;
  }
  return divisionListData;
}

Map<String, dynamic> $DivisionListDataToJson(DivisionListData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['class_id'] = entity.classId;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  data['school_class'] = entity.schoolClass?.toJson();
  return data;
}

extension DivisionListDataExtension on DivisionListData {
  DivisionListData copyWith({
    int? id,
    String? name,
    int? classId,
    int? status,
    String? createdAt,
    String? updatedAt,
    DivisionListDataSchoolClass? schoolClass,
  }) {
    return DivisionListData()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..classId = classId ?? this.classId
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt
      ..schoolClass = schoolClass ?? this.schoolClass;
  }
}

DivisionListDataSchoolClass $DivisionListDataSchoolClassFromJson(
    Map<String, dynamic> json) {
  final DivisionListDataSchoolClass divisionListDataSchoolClass = DivisionListDataSchoolClass();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    divisionListDataSchoolClass.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    divisionListDataSchoolClass.name = name;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    divisionListDataSchoolClass.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    divisionListDataSchoolClass.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    divisionListDataSchoolClass.updatedAt = updatedAt;
  }
  return divisionListDataSchoolClass;
}

Map<String, dynamic> $DivisionListDataSchoolClassToJson(
    DivisionListDataSchoolClass entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension DivisionListDataSchoolClassExtension on DivisionListDataSchoolClass {
  DivisionListDataSchoolClass copyWith({
    int? id,
    String? name,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return DivisionListDataSchoolClass()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}