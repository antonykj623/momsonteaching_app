import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/dashboard_data_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/dashboard_data_entity.g.dart';

@JsonSerializable()
class DashboardDataEntity {
	bool? success = false;
	String? message = '';
	DashboardDataFilter? filter;
	DashboardDataData? data;

	DashboardDataEntity();

	factory DashboardDataEntity.fromJson(Map<String, dynamic> json) => $DashboardDataEntityFromJson(json);

	Map<String, dynamic> toJson() => $DashboardDataEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class DashboardDataFilter {
	int? year = 0;
	int? month = 0;

	DashboardDataFilter();

	factory DashboardDataFilter.fromJson(Map<String, dynamic> json) => $DashboardDataFilterFromJson(json);

	Map<String, dynamic> toJson() => $DashboardDataFilterToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class DashboardDataData {
	@JSONField(name: "teaching_hours_sum")
	int? teachingHoursSum = 0;
	@JSONField(name: "attendance_percentage")
	double? attendancePercentage;
	@JSONField(name: "attendance_total")
	int? attendanceTotal = 0;
	@JSONField(name: "attendance_present")
	int? attendancePresent = 0;
	@JSONField(name: "admins_count")
	int? adminsCount = 0;
	DashboardDataDataFees? fees;

	DashboardDataData();

	factory DashboardDataData.fromJson(Map<String, dynamic> json) => $DashboardDataDataFromJson(json);

	Map<String, dynamic> toJson() => $DashboardDataDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class DashboardDataDataFees {
	@JSONField(name: "collected_amount")
	int? collectedAmount = 0;
	@JSONField(name: "collected_count")
	int? collectedCount = 0;
	@JSONField(name: "pending_amount")
	int? pendingAmount = 0;
	@JSONField(name: "pending_count")
	int? pendingCount = 0;

	DashboardDataDataFees();

	factory DashboardDataDataFees.fromJson(Map<String, dynamic> json) => $DashboardDataDataFeesFromJson(json);

	Map<String, dynamic> toJson() => $DashboardDataDataFeesToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}