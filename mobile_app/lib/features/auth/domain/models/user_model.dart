import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class UserModel {
  const UserModel({
    required this.id,
    this.email,
    this.name,
    this.avatarUrl,
    this.phone,
    this.city,
    this.state,
    this.country,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String? email;
  final String? name;
  final String? avatarUrl;
  final String? phone;
  final String? city;
  final String? state;
  final String? country;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}
