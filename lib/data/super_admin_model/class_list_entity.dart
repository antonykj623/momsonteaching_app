import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/class_list_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/class_list_entity.g.dart';

@JsonSerializable()
class ClassListEntity {
	bool? success = false;
	String? message = '';
	List<ClassListData>? data = [];

	ClassListEntity();

	factory ClassListEntity.fromJson(Map<String, dynamic> json) => $ClassListEntityFromJson(json);

	Map<String, dynamic> toJson() => $ClassListEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class ClassListData {
	int? id = 0;
	String? name = '';
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	ClassListData();

	factory ClassListData.fromJson(Map<String, dynamic> json) => $ClassListDataFromJson(json);

	Map<String, dynamic> toJson() => $ClassListDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}