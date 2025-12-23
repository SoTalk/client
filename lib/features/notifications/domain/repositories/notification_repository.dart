import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/notification_settings.dart';

/// Notification repository interface
/// Defines contract for notification operations
abstract class NotificationRepository {
  /// Get notification settings
  Future<Either<Failure, NotificationSettings>> getSettings();

  /// Update notification settings
  /// Returns updated settings entity
  Future<Either<Failure, NotificationSettings>> updateSettings({
    bool? messagesEnabled,
    bool? groupsEnabled,
    bool? channelsEnabled,
    bool? paymentsEnabled,
    bool? mentionsEnabled,
    bool? reactionsEnabled,
    bool? soundEnabled,
    bool? vibrationEnabled,
  });

  /// Get unread notification count
  Future<Either<Failure, int>> getUnreadCount();

  /// Mark notification as read
  Future<Either<Failure, void>> markAsRead(String notificationId);

  /// Mark all notifications as read
  Future<Either<Failure, void>> markAllAsRead();

  /// Delete notification
  Future<Either<Failure, void>> deleteNotification(String notificationId);
}
