/// Models matching `GET /api/notifications/` from `fco-b`.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.severity,
    required this.actionUrl,
    required this.isRead,
    required this.createdAt,
  });

  final int id;
  final String title;
  final String message;
  final String category;
  final String severity;
  final String actionUrl;
  final bool isRead;
  final String createdAt;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      category: category,
      severity: severity,
      actionUrl: actionUrl,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? 'Info',
      message: json['message'] as String? ?? '',
      category: json['category'] as String? ?? 'info',
      severity: json['severity'] as String? ?? 'info',
      actionUrl: json['action_url'] as String? ?? '',
      isRead: json['is_read'] as bool? ?? false,
      createdAt: json['created_at'] as String? ?? '',
    );
  }
}

class NotificationFeed {
  const NotificationFeed({
    required this.unreadCount,
    required this.items,
  });

  const NotificationFeed.empty()
      : unreadCount = 0,
        items = const [];

  final int unreadCount;
  final List<AppNotification> items;

  factory NotificationFeed.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'] as List<dynamic>? ?? const [];
    return NotificationFeed(
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      items: rawResults
          .whereType<Map<String, dynamic>>()
          .map(AppNotification.fromJson)
          .toList(),
    );
  }
}
