import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/teachers_list_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/teachers_list_entity.g.dart';

@JsonSerializable()
class TeachersListEntity {
	bool? success = false;
	String? token = '';
	List<TeachersListData>? data = [];

	TeachersListEntity();

	factory TeachersListEntity.fromJson(Map<String, dynamic> json) => $TeachersListEntityFromJson(json);

	Map<String, dynamic> toJson() => $TeachersListEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class TeachersListData {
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

	TeachersListData();

	factory TeachersListData.fromJson(Map<String, dynamic> json) => $TeachersListDataFromJson(json);

	Map<String, dynamic> toJson() => $TeachersListDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}