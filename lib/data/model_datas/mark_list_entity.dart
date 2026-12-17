import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/mark_list_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/mark_list_entity.g.dart';

@JsonSerializable()
class MarkListEntity {
	bool success = false;
	String? message = '';
	List<MarkListData>? data = [];

	MarkListEntity();

	factory MarkListEntity.fromJson(Map<String, dynamic> json) => $MarkListEntityFromJson(json);

	Map<String, dynamic> toJson() => $MarkListEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class MarkListData {
	int? id = 0;
	@JSONField(name: "teacher_id")
	int? teacherId = 0;
	@JSONField(name: "exam_id")
	int? examId = 0;
	@JSONField(name: "student_id")
	int? studentId = 0;
	@JSONField(name: "given_mark")
	double? givenMark=0;
	String? remarks = '';
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	MarkListData();

	factory MarkListData.fromJson(Map<String, dynamic> json) => $MarkListDataFromJson(json);

	Map<String, dynamic> toJson() => $MarkListDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}