// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageModel _$MessageModelFromJson(Map<String, dynamic> json) => MessageModel(
  id: json['id'] as String,
  conversationId: json['conversation_id'] as String,
  senderId: json['sender_id'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  content: json['content'] as String?,
  imageUrl: json['image_url'] as String?,
  isFlagged: json['is_flagged'] as bool? ?? false,
);

Map<String, dynamic> _$MessageModelToJson(MessageModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'conversation_id': instance.conversationId,
      'sender_id': instance.senderId,
      'content': instance.content,
      'image_url': instance.imageUrl,
      'is_flagged': instance.isFlagged,
      'created_at': instance.createdAt.toIso8601String(),
    };
