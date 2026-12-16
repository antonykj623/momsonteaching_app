import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/classmeeting_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/classmeeting_entity.g.dart';

@JsonSerializable()
class ClassmeetingEntity {
	bool success = false;
	String? message = '';
	List<ClassmeetingData>? data = [];

	ClassmeetingEntity();

	factory ClassmeetingEntity.fromJson(Map<String, dynamic> json) => $ClassmeetingEntityFromJson(json);

	Map<String, dynamic> toJson() => $ClassmeetingEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class ClassmeetingData {
	int? id = 0;
	@JSONField(name: "student_id")
	int? studentId = 0;
	@JSONField(name: "teacher_id")
	int? teacherId = 0;
	@JSONField(name: "class_id")
	int? classId = 0;
	@JSONField(name: "division_id")
	int? divisionId = 0;
	String? title = '';
	String? description = '';
	@JSONField(name: "meeting_link")
	String? meetingLink = '';
	@JSONField(name: "starting_time")
	String? startingTime = '';
	@JSONField(name: "ending_time")
	String? endingTime = '';
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';
	@JSONField(name: "school_class")
	ClassmeetingDataSchoolClass? schoolClass;
	ClassmeetingDataDivision? division;

	ClassmeetingData();

	factory ClassmeetingData.fromJson(Map<String, dynamic> json) => $ClassmeetingDataFromJson(json);

	Map<String, dynamic> toJson() => $ClassmeetingDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class ClassmeetingDataSchoolClass {
	int? id = 0;
	String? name = '';
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	ClassmeetingDataSchoolClass();

	factory ClassmeetingDataSchoolClass.fromJson(Map<String, dynamic> json) => $ClassmeetingDataSchoolClassFromJson(json);

	Map<String, dynamic> toJson() => $ClassmeetingDataSchoolClassToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class ClassmeetingDataDivision {
	int? id = 0;
	String? name = '';
	@JSONField(name: "class_id")
	int? classId = 0;
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	ClassmeetingDataDivision();

	factory ClassmeetingDataDivision.fromJson(Map<String, dynamic> json) => $ClassmeetingDataDivisionFromJson(json);

	Map<String, dynamic> toJson() => $ClassmeetingDataDivisionToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}