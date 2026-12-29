import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/s_admin_attendance_report_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/s_admin_attendance_report_entity.g.dart';

@JsonSerializable()
class SAdminAttendanceReportEntity {
	bool? success = false;
	String? message = '';
	List<SAdminAttendanceReportData>? data = [];

	SAdminAttendanceReportEntity();

	factory SAdminAttendanceReportEntity.fromJson(Map<String, dynamic> json) => $SAdminAttendanceReportEntityFromJson(json);

	Map<String, dynamic> toJson() => $SAdminAttendanceReportEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class SAdminAttendanceReportData {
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
	SAdminAttendanceReportDataStudent? student;
	@JSONField(name: "school_class")
	SAdminAttendanceReportDataSchoolClass? schoolClass;
	SAdminAttendanceReportDataDivision? division;

	SAdminAttendanceReportData();

	factory SAdminAttendanceReportData.fromJson(Map<String, dynamic> json) => $SAdminAttendanceReportDataFromJson(json);

	Map<String, dynamic> toJson() => $SAdminAttendanceReportDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class SAdminAttendanceReportDataStudent {
	int id = 0;
	String? name = '';
	@JSONField(name: "class")
	int classId = 0;
	int division = 0;
	@JSONField(name: "parent_id")
	int parentId = 0;
	int status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	SAdminAttendanceReportDataStudent();

	factory SAdminAttendanceReportDataStudent.fromJson(Map<String, dynamic> json) => $SAdminAttendanceReportDataStudentFromJson(json);

	Map<String, dynamic> toJson() => $SAdminAttendanceReportDataStudentToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class SAdminAttendanceReportDataSchoolClass {
	int? id = 0;
	String? name = '';
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	SAdminAttendanceReportDataSchoolClass();

	factory SAdminAttendanceReportDataSchoolClass.fromJson(Map<String, dynamic> json) => $SAdminAttendanceReportDataSchoolClassFromJson(json);

	Map<String, dynamic> toJson() => $SAdminAttendanceReportDataSchoolClassToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class SAdminAttendanceReportDataDivision {
	int? id = 0;
	String? name = '';
	@JSONField(name: "class_id")
	int? classId = 0;
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	SAdminAttendanceReportDataDivision();

	factory SAdminAttendanceReportDataDivision.fromJson(Map<String, dynamic> json) => $SAdminAttendanceReportDataDivisionFromJson(json);

	Map<String, dynamic> toJson() => $SAdminAttendanceReportDataDivisionToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}