import '../../../../core/network/api_client.dart';
import 'models/notification_model.dart';

/// Repository fetching and updating user notifications from `fco-b`.
class NotificationsRepository {
  NotificationsRepository({required this._apiClient});

  final ApiClient _apiClient;

  Future<NotificationFeed> fetchNotifications({
    bool unreadOnly = false,
    int limit = 25,
  }) async {
    final json = await _apiClient.getMap(
      '/notifications/',
      queryParameters: {
        'limit': limit,
        if (unreadOnly) 'unread_only': 'true',
      },
    );
    return NotificationFeed.fromJson(json);
  }

  Future<int> markAsRead(int id) async {
    final json = await _apiClient.postMap('/notifications/$id/read/');
    return (json['unread_count'] as num?)?.toInt() ?? 0;
  }

  Future<void> markAllAsRead() async {
    await _apiClient.postMap('/notifications/read-all/');
  }
}
