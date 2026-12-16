import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/model_datas/home_work_list_entity.dart';

HomeWorkListEntity $HomeWorkListEntityFromJson(Map<String, dynamic> json) {
  final HomeWorkListEntity homeWorkListEntity = HomeWorkListEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    homeWorkListEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    homeWorkListEntity.message = message;
  }
  final List<HomeWorkListData>? data = (json['data'] as List<dynamic>?)
      ?.map(
          (e) => jsonConvert.convert<HomeWorkListData>(e) as HomeWorkListData)
      .toList();
  if (data != null) {
    homeWorkListEntity.data = data;
  }
  return homeWorkListEntity;
}

Map<String, dynamic> $HomeWorkListEntityToJson(HomeWorkListEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.map((v) => v.toJson()).toList();
  return data;
}

extension HomeWorkListEntityExtension on HomeWorkListEntity {
  HomeWorkListEntity copyWith({
    bool? success,
    String? message,
    List<HomeWorkListData>? data,
  }) {
    return HomeWorkListEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data;
  }
}

HomeWorkListData $HomeWorkListDataFromJson(Map<String, dynamic> json) {
  final HomeWorkListData homeWorkListData = HomeWorkListData();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    homeWorkListData.id = id;
  }
  final int? teacherId = jsonConvert.convert<int>(json['teacher_id']);
  if (teacherId != null) {
    homeWorkListData.teacherId = teacherId;
  }
  final int? studentId = jsonConvert.convert<int>(json['student_id']);
  if (studentId != null) {
    homeWorkListData.studentId = studentId;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    homeWorkListData.classId = classId;
  }
  final int? divisionId = jsonConvert.convert<int>(json['division_id']);
  if (divisionId != null) {
    homeWorkListData.divisionId = divisionId;
  }
  final String? title = jsonConvert.convert<String>(json['title']);
  if (title != null) {
    homeWorkListData.title = title;
  }
  final String? description = jsonConvert.convert<String>(json['description']);
  if (description != null) {
    homeWorkListData.description = description;
  }
  final int? completionStatus = jsonConvert.convert<int>(
      json['completion_status']);
  if (completionStatus != null) {
    homeWorkListData.completionStatus = completionStatus;
  }
  final String? file = jsonConvert.convert<String>(json['file']);
  if (file != null) {
    homeWorkListData.file = file;
  }
  final String? remarks = jsonConvert.convert<String>(json['remarks']);
  if (remarks != null) {
    homeWorkListData.remarks = remarks;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    homeWorkListData.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    homeWorkListData.updatedAt = updatedAt;
  }
  final HomeWorkListDataSchoolClass? schoolClass = jsonConvert.convert<
      HomeWorkListDataSchoolClass>(json['school_class']);
  if (schoolClass != null) {
    homeWorkListData.schoolClass = schoolClass;
  }
  final HomeWorkListDataDivision? division = jsonConvert.convert<
      HomeWorkListDataDivision>(json['division']);
  if (division != null) {
    homeWorkListData.division = division;
  }
  return homeWorkListData;
}

Map<String, dynamic> $HomeWorkListDataToJson(HomeWorkListData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['teacher_id'] = entity.teacherId;
  data['student_id'] = entity.studentId;
  data['class_id'] = entity.classId;
  data['division_id'] = entity.divisionId;
  data['title'] = entity.title;
  data['description'] = entity.description;
  data['completion_status'] = entity.completionStatus;
  data['file'] = entity.file;
  data['remarks'] = entity.remarks;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  data['school_class'] = entity.schoolClass?.toJson();
  data['division'] = entity.division?.toJson();
  return data;
}

extension HomeWorkListDataExtension on HomeWorkListData {
  HomeWorkListData copyWith({
    int? id,
    int? teacherId,
    int? studentId,
    int? classId,
    int? divisionId,
    String? title,
    String? description,
    int? completionStatus,
    String? file,
    String? remarks,
    String? createdAt,
    String? updatedAt,
    HomeWorkListDataSchoolClass? schoolClass,
    HomeWorkListDataDivision? division,
  }) {
    return HomeWorkListData()
      ..id = id ?? this.id
      ..teacherId = teacherId ?? this.teacherId
      ..studentId = studentId ?? this.studentId
      ..classId = classId ?? this.classId
      ..divisionId = divisionId ?? this.divisionId
      ..title = title ?? this.title
      ..description = description ?? this.description
      ..completionStatus = completionStatus ?? this.completionStatus
      ..file = file ?? this.file
      ..remarks = remarks ?? this.remarks
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt
      ..schoolClass = schoolClass ?? this.schoolClass
      ..division = division ?? this.division;
  }
}

HomeWorkListDataSchoolClass $HomeWorkListDataSchoolClassFromJson(
    Map<String, dynamic> json) {
  final HomeWorkListDataSchoolClass homeWorkListDataSchoolClass = HomeWorkListDataSchoolClass();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    homeWorkListDataSchoolClass.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    homeWorkListDataSchoolClass.name = name;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    homeWorkListDataSchoolClass.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    homeWorkListDataSchoolClass.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    homeWorkListDataSchoolClass.updatedAt = updatedAt;
  }
  return homeWorkListDataSchoolClass;
}

Map<String, dynamic> $HomeWorkListDataSchoolClassToJson(
    HomeWorkListDataSchoolClass entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension HomeWorkListDataSchoolClassExtension on HomeWorkListDataSchoolClass {
  HomeWorkListDataSchoolClass copyWith({
    int? id,
    String? name,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return HomeWorkListDataSchoolClass()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}

HomeWorkListDataDivision $HomeWorkListDataDivisionFromJson(
    Map<String, dynamic> json) {
  final HomeWorkListDataDivision homeWorkListDataDivision = HomeWorkListDataDivision();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    homeWorkListDataDivision.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    homeWorkListDataDivision.name = name;
  }
  final int? classId = jsonConvert.convert<int>(json['class_id']);
  if (classId != null) {
    homeWorkListDataDivision.classId = classId;
  }
  final int? status = jsonConvert.convert<int>(json['status']);
  if (status != null) {
    homeWorkListDataDivision.status = status;
  }
  final String? createdAt = jsonConvert.convert<String>(json['created_at']);
  if (createdAt != null) {
    homeWorkListDataDivision.createdAt = createdAt;
  }
  final String? updatedAt = jsonConvert.convert<String>(json['updated_at']);
  if (updatedAt != null) {
    homeWorkListDataDivision.updatedAt = updatedAt;
  }
  return homeWorkListDataDivision;
}

Map<String, dynamic> $HomeWorkListDataDivisionToJson(
    HomeWorkListDataDivision entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['class_id'] = entity.classId;
  data['status'] = entity.status;
  data['created_at'] = entity.createdAt;
  data['updated_at'] = entity.updatedAt;
  return data;
}

extension HomeWorkListDataDivisionExtension on HomeWorkListDataDivision {
  HomeWorkListDataDivision copyWith({
    int? id,
    String? name,
    int? classId,
    int? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return HomeWorkListDataDivision()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..classId = classId ?? this.classId
      ..status = status ?? this.status
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}