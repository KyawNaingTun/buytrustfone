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
    this.isVerified = false,
    this.verifiedAt,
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

  /// Admin-controlled verification flag — `true` once an admin has reviewed
  /// the user. Sourced from `users.is_verified`. Excluded from
  /// json_serializable so the generated `.g.dart` keeps working without a
  /// build_runner re-run; overlaid via [UserModel.fromRow].
  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool isVerified;
  @JsonKey(includeFromJson: false, includeToJson: false)
  final DateTime? verifiedAt;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  /// Build a UserModel from a Supabase row, including the verified columns
  /// that json_serializable was told to skip.
  factory UserModel.fromRow(Map<String, dynamic> row) {
    final base = _$UserModelFromJson(row);
    final rawVerifiedAt = row['verified_at'];
    return UserModel(
      id: base.id,
      email: base.email,
      name: base.name,
      avatarUrl: base.avatarUrl,
      phone: base.phone,
      city: base.city,
      state: base.state,
      country: base.country,
      createdAt: base.createdAt,
      updatedAt: base.updatedAt,
      isVerified: row['is_verified'] == true,
      verifiedAt: rawVerifiedAt is String ? DateTime.tryParse(rawVerifiedAt) : null,
    );
  }

  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}
