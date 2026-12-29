import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/studentdata_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/studentdata_entity.g.dart';

@JsonSerializable()
class StudentdataEntity {
	bool success = false;
	String? message = '';
	List<StudentdataData>? data = [];

	StudentdataEntity();

	factory StudentdataEntity.fromJson(Map<String, dynamic> json) => $StudentdataEntityFromJson(json);

	Map<String, dynamic> toJson() => $StudentdataEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class StudentdataData {
	int id = 0;
	String? name = '';
	@JSONField(name: "class")
	int classid = 0;
	int division = 0;
	@JSONField(name: "parent_id")
	int? parentId = 0;
	int status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';
	@JSONField(name: "school_class")
	StudentdataDataSchoolClass? schoolClass;
	@JSONField(name: "division_info")
	StudentdataDataDivisionInfo? divisionInfo;
	@JSONField(name: "parent_user")
	StudentdataDataParentUser? parentUser;

	StudentdataData();

	factory StudentdataData.fromJson(Map<String, dynamic> json) => $StudentdataDataFromJson(json);

	Map<String, dynamic> toJson() => $StudentdataDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class StudentdataDataSchoolClass {
	int? id = 0;
	String? name = '';
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	StudentdataDataSchoolClass();

	factory StudentdataDataSchoolClass.fromJson(Map<String, dynamic> json) => $StudentdataDataSchoolClassFromJson(json);

	Map<String, dynamic> toJson() => $StudentdataDataSchoolClassToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class StudentdataDataDivisionInfo {
	int? id = 0;
	String? name = '';
	@JSONField(name: "class_id")
	int? classId = 0;
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	StudentdataDataDivisionInfo();

	factory StudentdataDataDivisionInfo.fromJson(Map<String, dynamic> json) => $StudentdataDataDivisionInfoFromJson(json);

	Map<String, dynamic> toJson() => $StudentdataDataDivisionInfoToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class StudentdataDataParentUser {
	int? id = 0;
	String? name = '';
	String? email = '';
	String? mobile = '';
	@JSONField(name: "user_type")
	int? userType = 0;
	@JSONField(name: "email_verified_at")
	String? emailVerifiedAt = '';
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	StudentdataDataParentUser();

	factory StudentdataDataParentUser.fromJson(Map<String, dynamic> json) => $StudentdataDataParentUserFromJson(json);

	Map<String, dynamic> toJson() => $StudentdataDataParentUserToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}