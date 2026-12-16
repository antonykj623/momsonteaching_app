import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/examlist_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/examlist_entity.g.dart';

@JsonSerializable()
class ExamlistEntity {
	bool success = false;
	String? message = '';
	List<ExamlistData>? data = [];

	ExamlistEntity();

	factory ExamlistEntity.fromJson(Map<String, dynamic> json) => $ExamlistEntityFromJson(json);

	Map<String, dynamic> toJson() => $ExamlistEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class ExamlistData {
	int? id = 0;
	String? name = '';
	String? description = '';
	@JSONField(name: "class_id")
	int? classId = 0;
	@JSONField(name: "division_id")
	int? divisionId = 0;
	@JSONField(name: "student_id")
	int? studentId = 0;
	@JSONField(name: "teacher_id")
	int? teacherId = 0;
	@JSONField(name: "total_mark")
	int? totalMark = 0;
	@JSONField(name: "subject_id")
	int? subjectId = 0;
	@JSONField(name: "conduct_date")
	String? conductDate = '';
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';
	@JSONField(name: "school_class")
	ExamlistDataSchoolClass? schoolClass;
	ExamlistDataDivision? division;

	ExamlistData();

	factory ExamlistData.fromJson(Map<String, dynamic> json) => $ExamlistDataFromJson(json);

	Map<String, dynamic> toJson() => $ExamlistDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class ExamlistDataSchoolClass {
	int? id = 0;
	String? name = '';
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	ExamlistDataSchoolClass();

	factory ExamlistDataSchoolClass.fromJson(Map<String, dynamic> json) => $ExamlistDataSchoolClassFromJson(json);

	Map<String, dynamic> toJson() => $ExamlistDataSchoolClassToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class ExamlistDataDivision {
	int? id = 0;
	String? name = '';
	@JSONField(name: "class_id")
	int? classId = 0;
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	ExamlistDataDivision();

	factory ExamlistDataDivision.fromJson(Map<String, dynamic> json) => $ExamlistDataDivisionFromJson(json);

	Map<String, dynamic> toJson() => $ExamlistDataDivisionToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}