class ConversationSummaryModel {
  const ConversationSummaryModel({
    required this.id,
    required this.buyerId,
    required this.sellerId,
    required this.createdAt,
    this.deviceId,
    this.deviceTitle,
    this.deviceImageUrl,
    this.otherUserName,
    this.otherUserAvatarUrl,
    this.lastMessage,
    this.lastMessageAt,
    this.isGroupChat = false,
  });

  final String id;
  final String? deviceId;
  final String buyerId;
  final String sellerId;
  final DateTime createdAt;
  final String? deviceTitle;
  final String? deviceImageUrl;
  final String? otherUserName;
  final String? otherUserAvatarUrl;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final bool isGroupChat;
}
