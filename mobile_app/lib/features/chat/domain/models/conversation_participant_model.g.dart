// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_participant_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConversationParticipantModel _$ConversationParticipantModelFromJson(
  Map<String, dynamic> json,
) => ConversationParticipantModel(
  id: json['id'] as String,
  conversationId: json['conversation_id'] as String,
  userId: json['user_id'] as String,
  role: $enumDecode(_$ParticipantRoleEnumMap, json['role']),
  joinedAt: DateTime.parse(json['joined_at'] as String),
  user: json['user'] == null
      ? null
      : ParticipantUserRef.fromJson(json['user'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ConversationParticipantModelToJson(
  ConversationParticipantModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'conversation_id': instance.conversationId,
  'user_id': instance.userId,
  'role': _$ParticipantRoleEnumMap[instance.role]!,
  'joined_at': instance.joinedAt.toIso8601String(),
  'user': instance.user,
};

const _$ParticipantRoleEnumMap = {
  ParticipantRole.buyer: 'buyer',
  ParticipantRole.seller: 'seller',
  ParticipantRole.admin: 'admin',
};

ParticipantUserRef _$ParticipantUserRefFromJson(Map<String, dynamic> json) =>
    ParticipantUserRef(
      name: json['name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
    );

Map<String, dynamic> _$ParticipantUserRefToJson(ParticipantUserRef instance) =>
    <String, dynamic>{'name': instance.name, 'avatar_url': instance.avatarUrl};
