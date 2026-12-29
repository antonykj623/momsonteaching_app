import 'package:momsonteaching_app/generated/json/base/json_field.dart';
import 'package:momsonteaching_app/generated/json/user_entity.g.dart';
import 'dart:convert';
export 'package:momsonteaching_app/generated/json/user_entity.g.dart';

@JsonSerializable()
class UserEntity {
	bool success = false;
	String? message = '';
	UserData? data;

	UserEntity();

	factory UserEntity.fromJson(Map<String, dynamic> json) => $UserEntityFromJson(json);

	Map<String, dynamic> toJson() => $UserEntityToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class UserData {
	String? token = '';
	@JSONField(name: "token_type")
	String? tokenType = '';
	UserDataUser? user;

	UserData();

	factory UserData.fromJson(Map<String, dynamic> json) => $UserDataFromJson(json);

	Map<String, dynamic> toJson() => $UserDataToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}

@JsonSerializable()
class UserDataUser {
	int? id = 0;
	String? name = '';
	dynamic username;
	String? email = '';
	@JSONField(name: "user_type")
	int? userType = 0;

	UserDataUser();

	factory UserDataUser.fromJson(Map<String, dynamic> json) => $UserDataUserFromJson(json);

	Map<String, dynamic> toJson() => $UserDataUserToJson(this);

	@override
	String toString() {
		return jsonEncode(this);
	}
}