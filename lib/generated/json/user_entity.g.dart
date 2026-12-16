import 'package:momsonteaching_app/generated/json/base/json_convert_content.dart';
import 'package:momsonteaching_app/data/model_datas/user_entity.dart';

UserEntity $UserEntityFromJson(Map<String, dynamic> json) {
  final UserEntity userEntity = UserEntity();
  final bool? success = jsonConvert.convert<bool>(json['success']);
  if (success != null) {
    userEntity.success = success;
  }
  final String? message = jsonConvert.convert<String>(json['message']);
  if (message != null) {
    userEntity.message = message;
  }
  final UserData? data = jsonConvert.convert<UserData>(json['data']);
  if (data != null) {
    userEntity.data = data;
  }
  return userEntity;
}

Map<String, dynamic> $UserEntityToJson(UserEntity entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['success'] = entity.success;
  data['message'] = entity.message;
  data['data'] = entity.data?.toJson();
  return data;
}

extension UserEntityExtension on UserEntity {
  UserEntity copyWith({
    bool? success,
    String? message,
    UserData? data,
  }) {
    return UserEntity()
      ..success = success ?? this.success
      ..message = message ?? this.message
      ..data = data ?? this.data;
  }
}

UserData $UserDataFromJson(Map<String, dynamic> json) {
  final UserData userData = UserData();
  final String? token = jsonConvert.convert<String>(json['token']);
  if (token != null) {
    userData.token = token;
  }
  final String? tokenType = jsonConvert.convert<String>(json['token_type']);
  if (tokenType != null) {
    userData.tokenType = tokenType;
  }
  final UserDataUser? user = jsonConvert.convert<UserDataUser>(json['user']);
  if (user != null) {
    userData.user = user;
  }
  return userData;
}

Map<String, dynamic> $UserDataToJson(UserData entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['token'] = entity.token;
  data['token_type'] = entity.tokenType;
  data['user'] = entity.user?.toJson();
  return data;
}

extension UserDataExtension on UserData {
  UserData copyWith({
    String? token,
    String? tokenType,
    UserDataUser? user,
  }) {
    return UserData()
      ..token = token ?? this.token
      ..tokenType = tokenType ?? this.tokenType
      ..user = user ?? this.user;
  }
}

UserDataUser $UserDataUserFromJson(Map<String, dynamic> json) {
  final UserDataUser userDataUser = UserDataUser();
  final int? id = jsonConvert.convert<int>(json['id']);
  if (id != null) {
    userDataUser.id = id;
  }
  final String? name = jsonConvert.convert<String>(json['name']);
  if (name != null) {
    userDataUser.name = name;
  }
  final dynamic username = json['username'];
  if (username != null) {
    userDataUser.username = username;
  }
  final String? email = jsonConvert.convert<String>(json['email']);
  if (email != null) {
    userDataUser.email = email;
  }
  final int? userType = jsonConvert.convert<int>(json['user_type']);
  if (userType != null) {
    userDataUser.userType = userType;
  }
  return userDataUser;
}

Map<String, dynamic> $UserDataUserToJson(UserDataUser entity) {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['id'] = entity.id;
  data['name'] = entity.name;
  data['username'] = entity.username;
  data['email'] = entity.email;
  data['user_type'] = entity.userType;
  return data;
}

extension UserDataUserExtension on UserDataUser {
  UserDataUser copyWith({
    int? id,
    String? name,
    dynamic username,
    String? email,
    int? userType,
  }) {
    return UserDataUser()
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..username = username ?? this.username
      ..email = email ?? this.email
      ..userType = userType ?? this.userType;
  }
}