import '../../../../core/notifications/notification_templates.dart';

enum NotificationType { event, news }

/// A row from the unified `notifications` table.
///
/// `type=='event'` rows render via [NotificationTemplates] using `key`+`params`.
/// `type=='news'` rows store the title/body/action directly inside `params`.
class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    this.key,
    required this.params,
    required this.isRead,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final NotificationType type;
  final String? key;
  final Map<String, String> params;
  final bool isRead;
  final DateTime createdAt;

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final rawParams = json['params'];
    final paramsMap = <String, String>{};
    if (rawParams is Map) {
      for (final entry in rawParams.entries) {
        paramsMap[entry.key.toString()] = entry.value?.toString() ?? '';
      }
    }
    return NotificationModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      type: json['type'] == 'news'
          ? NotificationType.news
          : NotificationType.event,
      key: json['key'] as String?,
      params: paramsMap,
      isRead: (json['is_read'] as bool?) ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  String localizedTitle(String langCode) {
    if (type == NotificationType.news) return params['title'] ?? '';
    final k = key;
    if (k == null) return '';
    final template = NotificationTemplates.of(langCode)[k];
    return template?.title(params) ?? k;
  }

  String localizedBody(String langCode) {
    if (type == NotificationType.news) return params['body'] ?? '';
    final k = key;
    if (k == null) return '';
    final template = NotificationTemplates.of(langCode)[k];
    return template?.body(params) ?? '';
  }

  bool get hasNewsAction =>
      type == NotificationType.news &&
      (params['action_type'] ?? 'none') != 'none' &&
      (params['action_url'] ?? '').isNotEmpty;

  String? get actionType => params['action_type'];
  String? get actionUrl => params['action_url'];
  String? get newsId => params['news_id'];

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      userId: userId,
      type: type,
      key: key,
      params: params,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }
}
