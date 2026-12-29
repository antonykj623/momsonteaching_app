import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/important_notes_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/important_notes_entity.g.dart';

@JsonSerializable()
class ImportantNotesEntity {
	bool success = false;
	String? message = '';
	List<ImportantNotesData>? data = [];

	ImportantNotesEntity();

	factory ImportantNotesEntity.fromJson(Map<String, dynamic> json) => $ImportantNotesEntityFromJson(json);

	Map<String, dynamic> toJson() => $ImportantNotesEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class ImportantNotesData {
	int? id = 0;
	@JSONField(name: "teacher_id")
	int? teacherId = 0;
	@JSONField(name: "student_id")
	int? studentId = 0;
	@JSONField(name: "class_id")
	int? classId = 0;
	@JSONField(name: "division_id")
	int? divisionId = 0;
	String? title = '';
	String? description = '';
	String? files = '';
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';
	@JSONField(name: "school_class")
	ImportantNotesDataSchoolClass? schoolClass;
	ImportantNotesDataDivision? division;

	ImportantNotesData();

	factory ImportantNotesData.fromJson(Map<String, dynamic> json) => $ImportantNotesDataFromJson(json);

	Map<String, dynamic> toJson() => $ImportantNotesDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class ImportantNotesDataSchoolClass {
	int? id = 0;
	String? name = '';
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	ImportantNotesDataSchoolClass();

	factory ImportantNotesDataSchoolClass.fromJson(Map<String, dynamic> json) => $ImportantNotesDataSchoolClassFromJson(json);

	Map<String, dynamic> toJson() => $ImportantNotesDataSchoolClassToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class ImportantNotesDataDivision {
	int? id = 0;
	String? name = '';
	@JSONField(name: "class_id")
	int? classId = 0;
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	ImportantNotesDataDivision();

	factory ImportantNotesDataDivision.fromJson(Map<String, dynamic> json) => $ImportantNotesDataDivisionFromJson(json);

	Map<String, dynamic> toJson() => $ImportantNotesDataDivisionToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}