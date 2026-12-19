import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/class_models_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/class_models_entity.g.dart';

@JsonSerializable()
class ClassModelsEntity {
	bool? success = false;
	String? message = '';
	List<ClassModelsData>? data = [];

	ClassModelsEntity();

	factory ClassModelsEntity.fromJson(Map<String, dynamic> json) => $ClassModelsEntityFromJson(json);

	Map<String, dynamic> toJson() => $ClassModelsEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class ClassModelsData {
	int? id = 0;
	String? name = '';
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	ClassModelsData();

	factory ClassModelsData.fromJson(Map<String, dynamic> json) => $ClassModelsDataFromJson(json);

	Map<String, dynamic> toJson() => $ClassModelsDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}