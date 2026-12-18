import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/division_list_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/division_list_entity.g.dart';

@JsonSerializable()
class DivisionListEntity {
	bool? success = false;
	String? message = '';
	List<DivisionListData>? data = [];

	DivisionListEntity();

	factory DivisionListEntity.fromJson(Map<String, dynamic> json) => $DivisionListEntityFromJson(json);

	Map<String, dynamic> toJson() => $DivisionListEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class DivisionListData {
	int? id = 0;
	String? name = '';
	@JSONField(name: "class_id")
	int? classId = 0;
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';
	@JSONField(name: "school_class")
	DivisionListDataSchoolClass? schoolClass;

	DivisionListData();

	factory DivisionListData.fromJson(Map<String, dynamic> json) => $DivisionListDataFromJson(json);

	Map<String, dynamic> toJson() => $DivisionListDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class DivisionListDataSchoolClass {
	int? id = 0;
	String? name = '';
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	DivisionListDataSchoolClass();

	factory DivisionListDataSchoolClass.fromJson(Map<String, dynamic> json) => $DivisionListDataSchoolClassFromJson(json);

	Map<String, dynamic> toJson() => $DivisionListDataSchoolClassToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}