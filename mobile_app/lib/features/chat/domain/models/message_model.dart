import 'package:json_annotation/json_annotation.dart';

part 'message_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class MessageModel {
  const MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.createdAt,
    this.content,
    this.imageUrl,
    this.isFlagged = false,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String? content;
  final String? imageUrl;
  final bool isFlagged;
  final DateTime createdAt;

  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
  bool get hasText => content != null && content!.trim().isNotEmpty;

  factory MessageModel.fromJson(Map<String, dynamic> json) =>
      _$MessageModelFromJson(json);

  Map<String, dynamic> toJson() => _$MessageModelToJson(this);
}
