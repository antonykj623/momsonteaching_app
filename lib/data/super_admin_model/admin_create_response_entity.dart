import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/admin_create_response_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/admin_create_response_entity.g.dart';

@JsonSerializable()
class AdminCreateResponseEntity {
	bool? success = false;
	String? message = '';
	AdminCreateResponseData? data;
	@JSONField(name: "created_by_token")
	String? createdByToken = '';

	AdminCreateResponseEntity();

	factory AdminCreateResponseEntity.fromJson(Map<String, dynamic> json) => $AdminCreateResponseEntityFromJson(json);

	Map<String, dynamic> toJson() => $AdminCreateResponseEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class AdminCreateResponseData {
	int? id = 0;
	String? name = '';
	String? email = '';
	String? mobile = '';
	@JSONField(name: "user_type")
	String? userType = '';
	@JSONField(name: "created_at")
	String? createdAt = '';

	AdminCreateResponseData();

	factory AdminCreateResponseData.fromJson(Map<String, dynamic> json) => $AdminCreateResponseDataFromJson(json);

	Map<String, dynamic> toJson() => $AdminCreateResponseDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}