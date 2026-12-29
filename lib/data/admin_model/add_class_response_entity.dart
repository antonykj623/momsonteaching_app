import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/add_class_response_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/add_class_response_entity.g.dart';

@JsonSerializable()
class AddClassResponseEntity {
	bool? success = false;
	String? message = '';
	AddClassResponseData? data;

	AddClassResponseEntity();

	factory AddClassResponseEntity.fromJson(Map<String, dynamic> json) => $AddClassResponseEntityFromJson(json);

	Map<String, dynamic> toJson() => $AddClassResponseEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class AddClassResponseData {
	String? name = '';
	int? status = 0;
	@JSONField(name: "updated_at")
	String? updatedAt = '';
	@JSONField(name: "created_at")
	String? createdAt = '';
	int? id = 0;

	AddClassResponseData();

	factory AddClassResponseData.fromJson(Map<String, dynamic> json) => $AddClassResponseDataFromJson(json);

	Map<String, dynamic> toJson() => $AddClassResponseDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}