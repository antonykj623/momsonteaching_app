import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/super_admin_model/dashboard_data_entity.dart';

DashboardDataEntity $DashboardDataEntityFromJson(Map<String, dynamic> json) {
  final DashboardDataEntity dashboardDataEntity = DashboardDataEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    dashboardDataEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    dashboardDataEntity.message = message;
  }
  final DashboardDataFilter? filter = jsonConvert.convert<DashboardDataFilter>(
      json['filter']);
  if (filter != null) {
    dashboardDataEntity.filter = filter;
  }
  final DashboardDataData? data = jsonConvert.convert<DashboardDataData>(
      json['data']);
  if (data != null) {
    dashboardDataEntity.data = data;
  }
  return dashboardDataEntity;
}

Map<String, dynamic> $DashboardDataEntityToJson(DashboardDataEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['filter'] = entity.filter?.toJson();
  data['data'] = entity.data?.toJson();
  return data;
}

extension DashboardDataEntityExtension on DashboardDataEntity {
  DashboardDataEntity copyWith({
    bool? success,
    String? message,
    DashboardDataFilter? filter,
    DashboardDataData? data,
  }) {
    return DashboardDataEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..filter = filter ?? this.filter
      ..data = data ?? this.data;
  }
}

DashboardDataFilter $DashboardDataFilterFromJson(Map<String, dynamic> json) {
  final DashboardDataFilter dashboardDataFilter = DashboardDataFilter();
  final int? year = jsonConvert.convert<int>(json['year']);
  if (year != null) {
    dashboardDataFilter.year = year;
  }
  final int? month = jsonConvert.convert<int>(json['month']);
  if (month != null) {
    dashboardDataFilter.month = month;
  }
  return dashboardDataFilter;
}

Map<String, dynamic> $DashboardDataFilterToJson(DashboardDataFilter entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['year'] = entity.year;
  data['month'] = entity.month;
  return data;
}

extension DashboardDataFilterExtension on DashboardDataFilter {
  DashboardDataFilter copyWith({
    int? year,
    int? month,
  }) {
    return DashboardDataFilter()
      ..year = year ?? this.year
      ..month = month ?? this.month;
  }
}

DashboardDataData $DashboardDataDataFromJson(Map<String, dynamic> json) {
  final DashboardDataData dashboardDataData = DashboardDataData();
  final int? teachingHoursSum = jsonConvert.convert<int>(
      json['teaching_hours_sum']);
  if (teachingHoursSum != null) {
    dashboardDataData.teachingHoursSum = teachingHoursSum;
  }
  final double? attendancePercentage = jsonConvert.convert<double>(
      json['attendance_percentage']);
  if (attendancePercentage != null) {
    dashboardDataData.attendancePercentage = attendancePercentage;
  }
  final int? attendanceTotal = jsonConvert.convert<int>(
      json['attendance_total']);
  if (attendanceTotal != null) {
    dashboardDataData.attendanceTotal = attendanceTotal;
  }
  final int? attendancePresent = jsonConvert.convert<int>(
      json['attendance_present']);
  if (attendancePresent != null) {
    dashboardDataData.attendancePresent = attendancePresent;
  }
  final int? adminsCount = jsonConvert.convert<int>(json['admins_count']);
  if (adminsCount != null) {
    dashboardDataData.adminsCount = adminsCount;
  }
  final DashboardDataDataFees? fees = jsonConvert.convert<
      DashboardDataDataFees>(json['fees']);
  if (fees != null) {
    dashboardDataData.fees = fees;
  }
  return dashboardDataData;
}

Map<String, dynamic> $DashboardDataDataToJson(DashboardDataData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['teaching_hours_sum'] = entity.teachingHoursSum;
  data['attendance_percentage'] = entity.attendancePercentage;
  data['attendance_total'] = entity.attendanceTotal;
  data['attendance_present'] = entity.attendancePresent;
  data['admins_count'] = entity.adminsCount;
  data['fees'] = entity.fees?.toJson();
  return data;
}

extension DashboardDataDataExtension on DashboardDataData {
  DashboardDataData copyWith({
    int? teachingHoursSum,
    double? attendancePercentage,
    int? attendanceTotal,
    int? attendancePresent,
    int? adminsCount,
    DashboardDataDataFees? fees,
  }) {
    return DashboardDataData()
      ..teachingHoursSum = teachingHoursSum ?? this.teachingHoursSum
      ..attendancePercentage = attendancePercentage ?? this.attendancePercentage
      ..attendanceTotal = attendanceTotal ?? this.attendanceTotal
      ..attendancePresent = attendancePresent ?? this.attendancePresent
      ..adminsCount = adminsCount ?? this.adminsCount
      ..fees = fees ?? this.fees;
  }
}

DashboardDataDataFees $DashboardDataDataFeesFromJson(
    Map<String, dynamic> json) {
  final DashboardDataDataFees dashboardDataDataFees = DashboardDataDataFees();
  final int? collectedAmount = jsonConvert.convert<int>(
      json['collected_amount']);
  if (collectedAmount != null) {
    dashboardDataDataFees.collectedAmount = collectedAmount;
  }
  final int? collectedCount = jsonConvert.convert<int>(json['collected_count']);
  if (collectedCount != null) {
    dashboardDataDataFees.collectedCount = collectedCount;
  }
  final int? pendingAmount = jsonConvert.convert<int>(json['pending_amount']);
  if (pendingAmount != null) {
    dashboardDataDataFees.pendingAmount = pendingAmount;
  }
  final int? pendingCount = jsonConvert.convert<int>(json['pending_count']);
  if (pendingCount != null) {
    dashboardDataDataFees.pendingCount = pendingCount;
  }
  return dashboardDataDataFees;
}

Map<String, dynamic> $DashboardDataDataFeesToJson(
    DashboardDataDataFees entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['collected_amount'] = entity.collectedAmount;
  data['collected_count'] = entity.collectedCount;
  data['pending_amount'] = entity.pendingAmount;
  data['pending_count'] = entity.pendingCount;
  return data;
}

extension DashboardDataDataFeesExtension on DashboardDataDataFees {
  DashboardDataDataFees copyWith({
    int? collectedAmount,
    int? collectedCount,
    int? pendingAmount,
    int? pendingCount,
  }) {
    return DashboardDataDataFees()
      ..collectedAmount = collectedAmount ?? this.collectedAmount
      ..collectedCount = collectedCount ?? this.collectedCount
      ..pendingAmount = pendingAmount ?? this.pendingAmount
      ..pendingCount = pendingCount ?? this.pendingCount;
  }
}