import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/working_hour_report_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/working_hour_report_entity.g.dart';

@JsonSerializable()
class WorkingHourReportEntity {
	bool? success = false;
	String? message = '';
	List<WorkingHourReportData>? data = [];

	WorkingHourReportEntity();

	factory WorkingHourReportEntity.fromJson(Map<String, dynamic> json) => $WorkingHourReportEntityFromJson(json);

	Map<String, dynamic> toJson() => $WorkingHourReportEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class WorkingHourReportData {
	int? id = 0;
	@JSONField(name: "teacher_id")
	int? teacherId = 0;
	@JSONField(name: "start_time")
	String? startTime = '';
	@JSONField(name: "end_time")
	String? endTime = '';
	@JSONField(name: "subject_id")
	int? subjectId = 0;
	@JSONField(name: "class_id")
	int? classId = 0;
	@JSONField(name: "division_id")
	int? divisionId = 0;
	@JSONField(name: "student_id")
	int? studentId = 0;
	String? description = '';
	String? remarks = '';
	@JSONField(name: "meeting_id")
	int? meetingId = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';
	@JSONField(name: "school_class")
	WorkingHourReportDataSchoolClass? schoolClass;
	WorkingHourReportDataDivision? division;

	WorkingHourReportData();

	factory WorkingHourReportData.fromJson(Map<String, dynamic> json) => $WorkingHourReportDataFromJson(json);

	Map<String, dynamic> toJson() => $WorkingHourReportDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class WorkingHourReportDataSchoolClass {
	int? id = 0;
	String? name = '';
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	WorkingHourReportDataSchoolClass();

	factory WorkingHourReportDataSchoolClass.fromJson(Map<String, dynamic> json) => $WorkingHourReportDataSchoolClassFromJson(json);

	Map<String, dynamic> toJson() => $WorkingHourReportDataSchoolClassToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class WorkingHourReportDataDivision {
	int? id = 0;
	String? name = '';
	@JSONField(name: "class_id")
	int? classId = 0;
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	WorkingHourReportDataDivision();

	factory WorkingHourReportDataDivision.fromJson(Map<String, dynamic> json) => $WorkingHourReportDataDivisionFromJson(json);

	Map<String, dynamic> toJson() => $WorkingHourReportDataDivisionToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}