// lib/models/user_model.dart
import 'dart:convert';
import '../utils/safe_parsing.dart';

class UserModel {
  String id = "";
  String uniqueId = "";
  String name = "";
  String email = "";
  String mobile = "";
  String? authToken = "";
  String? profileImageUrl = "";
  String? dateOfBirth = "";
  DateTime createdAt = DateTime.now();
  DateTime updatedAt = DateTime.now();

  UserModel();

  // Parse from API response
  factory UserModel.fromApiResponse(Map<String, dynamic> json) {
    final token = json['token']?.toString();
    final data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : <String, dynamic>{};
    return UserModel.fromApiUser(data, token: token);
  }

  /// Parse just the "data" object from the API (plus optional token).
  factory UserModel.fromApiUser(Map<String, dynamic> data, {String? token}) {
    DateTime? created;
    final createdRaw = data['createdDate'];
    if (createdRaw is int) {
      created = DateTime.fromMillisecondsSinceEpoch(createdRaw);
    } else if (createdRaw is String) {
      final intVal = int.tryParse(createdRaw);
      if (intVal != null) {
        created = DateTime.fromMillisecondsSinceEpoch(intVal);
      } else {
        created = DateTime.tryParse(createdRaw);
      }
    }

    UserModel userModel = UserModel();
    userModel.id = SafeParsing.parseString(data['_id'] ?? data['id'], defaultValue: "");
    userModel.uniqueId = SafeParsing.parseString(data['uniqueId'], defaultValue: "");
    userModel.name = SafeParsing.parseString(
      data['fullName'] ?? data['name'],
      defaultValue: "",
    );
    userModel.email = SafeParsing.parseString(data['email'], defaultValue: "");
    userModel.mobile = SafeParsing.parseString(
      data['mobile'] ?? data['phone'],
      defaultValue: "",
    );
    userModel.profileImageUrl = SafeParsing.parseString(
      data['profileImageUrl'],
      defaultValue: "",
    );
    userModel.dateOfBirth = SafeParsing.parseString(
      data['dateOfBirth'],
      defaultValue: "",
    );
    userModel.authToken = token;
    userModel.createdAt = created ?? DateTime.now();
    userModel.updatedAt = created ?? DateTime.now();

    return userModel;
  }

  factory UserModel.fromString(String jsonString) {
    try {
      final json = jsonDecode(jsonString);
      return UserModel.fromApiUser(json);
    } catch (e) {
      return UserModel();
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uniqueId': uniqueId,
      'name': name,
      'email': email,
      'mobile': mobile,
      'profileImageUrl': profileImageUrl,
      'dateOfBirth': dateOfBirth,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  UserModel copyWith({
    String? id,
    String? uniqueId,
    String? name,
    String? email,
    String? mobile,
    String? authToken,
    String? profileImageUrl,
    String? dateOfBirth,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel()
      ..id = id ?? this.id
      ..uniqueId = uniqueId ?? this.uniqueId
      ..name = name ?? this.name
      ..email = email ?? this.email
      ..mobile = mobile ?? this.mobile
      ..authToken = authToken ?? this.authToken
      ..profileImageUrl = profileImageUrl ?? this.profileImageUrl
      ..dateOfBirth = dateOfBirth ?? this.dateOfBirth
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}
