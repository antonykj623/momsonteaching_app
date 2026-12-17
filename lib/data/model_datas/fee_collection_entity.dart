import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/fee_collection_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/fee_collection_entity.g.dart';

@JsonSerializable()
class FeeCollectionEntity {
	bool success = false;
	String? message = '';
	List<FeeCollectionData>? data = [];

	FeeCollectionEntity();

	factory FeeCollectionEntity.fromJson(Map<String, dynamic> json) => $FeeCollectionEntityFromJson(json);

	Map<String, dynamic> toJson() => $FeeCollectionEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class FeeCollectionData {
	int? id = 0;
	String? name = '';
	String? description = '';
	@JSONField(name: "parent_id")
	int? parentId = 0;
	@JSONField(name: "student_id")
	int? studentId = 0;
	int? amount = 0;
	@JSONField(name: "paid_status")
	int? paidStatus = 0;
	@JSONField(name: "verified_status")
	int? verifiedStatus = 0;
	String? remarks = '';
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';
	FeeCollectionDataStudent? student;
	@JSONField(name: "parent_user")
	FeeCollectionDataParentUser? parentUser;

	FeeCollectionData();

	factory FeeCollectionData.fromJson(Map<String, dynamic> json) => $FeeCollectionDataFromJson(json);

	Map<String, dynamic> toJson() => $FeeCollectionDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class FeeCollectionDataStudent {
	int id = 0;
	String? name = '';
	@JSONField(name: "class")
	int classId = 0;
	int division = 0;
	@JSONField(name: "parent_id")
	int parentId = 0;
	int? status = 0;
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	FeeCollectionDataStudent();

	factory FeeCollectionDataStudent.fromJson(Map<String, dynamic> json) => $FeeCollectionDataStudentFromJson(json);

	Map<String, dynamic> toJson() => $FeeCollectionDataStudentToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class FeeCollectionDataParentUser {
	int? id = 0;
	String? name = '';
	String? email = '';
	String? mobile = '';
	@JSONField(name: "user_type")
	int? userType = 0;
	@JSONField(name: "email_verified_at")
	String? emailVerifiedAt = '';
	@JSONField(name: "created_at")
	String? createdAt = '';
	@JSONField(name: "updated_at")
	String? updatedAt = '';

	FeeCollectionDataParentUser();

	factory FeeCollectionDataParentUser.fromJson(Map<String, dynamic> json) => $FeeCollectionDataParentUserFromJson(json);

	Map<String, dynamic> toJson() => $FeeCollectionDataParentUserToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}