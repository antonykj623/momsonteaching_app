import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/parent_child_attendance_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/parent_child_attendance_entity.g.dart';

@JsonSerializable()
class ParentChildAttendanceEntity {
	bool? success = false;
	String? message = '';
	List<ParentChildAttendanceData>? data = [];

	ParentChildAttendanceEntity();

	factory ParentChildAttendanceEntity.fromJson(Map<String, dynamic> json) => $ParentChildAttendanceEntityFromJson(json);

	Map<String, dynamic> toJson() => $ParentChildAttendanceEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class ParentChildAttendanceData {
	int? id = 0;
	@JSONField(name: "class_id")
	int? classId = 0;
	@JSONField(name: "division_id")
	int? divisionId = 0;
	@JSONField(name: "student_id")
	int? studentId = 0;
	@JSONField(name: "teacher_id")
	int? teacherId = 0;
	int? present = 0;
	int? absent = 0;
	int? late = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';
	ParentChildAttendanceDataStudent? student;
	@JSONField(name: "school_class")
	ParentChildAttendanceDataSchoolClass? schoolClass;
	ParentChildAttendanceDataDivision? division;

	ParentChildAttendanceData();

	factory ParentChildAttendanceData.fromJson(Map<String, dynamic> json) => $ParentChildAttendanceDataFromJson(json);

	Map<String, dynamic> toJson() => $ParentChildAttendanceDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class ParentChildAttendanceDataStudent {
	int id = 0;
	String? name = '';
	@JSONField(name: "class")
	int classId = 0;
	int division = 0;
	@JSONField(name: "parent_id")
	int? parentId = 0;
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	ParentChildAttendanceDataStudent();

	factory ParentChildAttendanceDataStudent.fromJson(Map<String, dynamic> json) => $ParentChildAttendanceDataStudentFromJson(json);

	Map<String, dynamic> toJson() => $ParentChildAttendanceDataStudentToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class ParentChildAttendanceDataSchoolClass {
	int? id = 0;
	String? name = '';
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	ParentChildAttendanceDataSchoolClass();

	factory ParentChildAttendanceDataSchoolClass.fromJson(Map<String, dynamic> json) => $ParentChildAttendanceDataSchoolClassFromJson(json);

	Map<String, dynamic> toJson() => $ParentChildAttendanceDataSchoolClassToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class ParentChildAttendanceDataDivision {
	int? id = 0;
	String? name = '';
	@JSONField(name: "class_id")
	int? classId = 0;
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	ParentChildAttendanceDataDivision();

	factory ParentChildAttendanceDataDivision.fromJson(Map<String, dynamic> json) => $ParentChildAttendanceDataDivisionFromJson(json);

	Map<String, dynamic> toJson() => $ParentChildAttendanceDataDivisionToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}