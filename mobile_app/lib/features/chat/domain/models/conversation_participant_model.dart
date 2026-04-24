import 'package:json_annotation/json_annotation.dart';

part 'conversation_participant_model.g.dart';

enum ParticipantRole {
  @JsonValue('buyer')
  buyer,
  @JsonValue('seller')
  seller,
  @JsonValue('admin')
  admin,
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ConversationParticipantModel {
  const ConversationParticipantModel({
    required this.id,
    required this.conversationId,
    required this.userId,
    required this.role,
    required this.joinedAt,
    this.user,
  });

  final String id;
  final String conversationId;
  final String userId;
  final ParticipantRole role;
  final DateTime joinedAt;
  final ParticipantUserRef? user;

  factory ConversationParticipantModel.fromJson(Map<String, dynamic> json) =>
      _$ConversationParticipantModelFromJson(json);

  Map<String, dynamic> toJson() => _$ConversationParticipantModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ParticipantUserRef {
  const ParticipantUserRef({this.name, this.avatarUrl});

  final String? name;
  final String? avatarUrl;

  factory ParticipantUserRef.fromJson(Map<String, dynamic> json) =>
      _$ParticipantUserRefFromJson(json);

  Map<String, dynamic> toJson() => _$ParticipantUserRefToJson(this);
}
