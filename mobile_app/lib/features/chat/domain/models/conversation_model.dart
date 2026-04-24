import 'package:json_annotation/json_annotation.dart';

part 'conversation_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class ConversationModel {
  const ConversationModel({
    required this.id,
    required this.buyerId,
    required this.sellerId,
    required this.createdAt,
    this.deviceId,
    this.isGroupChat = false,
  });

  final String id;
  final String? deviceId;
  final String buyerId;
  final String sellerId;
  final bool isGroupChat;
  final DateTime createdAt;

  factory ConversationModel.fromJson(Map<String, dynamic> json) =>
      _$ConversationModelFromJson(json);

  Map<String, dynamic> toJson() => _$ConversationModelToJson(this);
}
