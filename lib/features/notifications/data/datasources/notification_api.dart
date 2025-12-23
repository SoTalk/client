import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/notification_model.dart';
import '../models/notification_settings_model.dart';

/// Notification API endpoints
@lazySingleton
class NotificationApi {
  final Dio _dio;

  NotificationApi(this._dio);

  /// Get notifications
  /// GET /api/v1/notifications
  Future<Map<String, dynamic>> getNotifications({
    int limit = 20,
    int offset = 0,
  }) async {
    final response = await _dio.get(
      ApiConstants.notifications,
      queryParameters: {
        'limit': limit,
        'offset': offset,
      },
    );
    return response.data;
  }

  /// Get unread count
  /// GET /api/v1/notifications/unread
  Future<int> getUnreadCount() async {
    final response = await _dio.get(ApiConstants.notificationsUnread);
    return response.data['count'] as int;
  }

  /// Mark notification as read
  /// POST /api/v1/notifications/:id/read
  Future<void> markAsRead(String notificationId) async {
    await _dio.post('${ApiConstants.notifications}/$notificationId/read');
  }

  /// Mark all notifications as read
  /// POST /api/v1/notifications/read-all
  Future<void> markAllAsRead() async {
    await _dio.post(ApiConstants.notificationsReadAll);
  }

  /// Delete notification
  /// DELETE /api/v1/notifications/:id
  Future<void> deleteNotification(String notificationId) async {
    await _dio.delete('${ApiConstants.notifications}/$notificationId');
  }

  /// Get notification settings
  /// GET /api/v1/notifications/settings
  Future<NotificationSettingsModel> getSettings() async {
    final response = await _dio.get(ApiConstants.notificationSettings);
    return NotificationSettingsModel.fromJson(response.data);
  }

  /// Update notification settings
  /// PUT /api/v1/notifications/settings
  Future<NotificationSettingsModel> updateSettings(Map<String, dynamic> body) async {
    final response = await _dio.put(
      ApiConstants.notificationSettings,
      data: body,
    );
    return NotificationSettingsModel.fromJson(response.data);
  }
}
