import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/home_work_list_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/home_work_list_entity.g.dart';

@JsonSerializable()
class HomeWorkListEntity {
	bool success = false;
	String? message = '';
	List<HomeWorkListData> data = [];

	HomeWorkListEntity();

	factory HomeWorkListEntity.fromJson(Map<String, dynamic> json) => $HomeWorkListEntityFromJson(json);

	Map<String, dynamic> toJson() => $HomeWorkListEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class HomeWorkListData {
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
	@JSONField(name: "completion_status")
	int? completionStatus = 0;
	String? file = '';
	String? remarks = '';
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';
	@JSONField(name: "school_class")
	HomeWorkListDataSchoolClass? schoolClass;
	HomeWorkListDataDivision? division;

	HomeWorkListData();

	factory HomeWorkListData.fromJson(Map<String, dynamic> json) => $HomeWorkListDataFromJson(json);

	Map<String, dynamic> toJson() => $HomeWorkListDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class HomeWorkListDataSchoolClass {
	int? id = 0;
	String? name = '';
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	HomeWorkListDataSchoolClass();

	factory HomeWorkListDataSchoolClass.fromJson(Map<String, dynamic> json) => $HomeWorkListDataSchoolClassFromJson(json);

	Map<String, dynamic> toJson() => $HomeWorkListDataSchoolClassToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class HomeWorkListDataDivision {
	int? id = 0;
	String? name = '';
	@JSONField(name: "class_id")
	int? classId = 0;
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	HomeWorkListDataDivision();

	factory HomeWorkListDataDivision.fromJson(Map<String, dynamic> json) => $HomeWorkListDataDivisionFromJson(json);

	Map<String, dynamic> toJson() => $HomeWorkListDataDivisionToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}