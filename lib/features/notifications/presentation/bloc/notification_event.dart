import 'package:equatable/equatable.dart';

/// Base class for all notification events
abstract class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load notification settings
class LoadNotificationSettingsEvent extends NotificationEvent {
  const LoadNotificationSettingsEvent();
}

/// Event to update notification settings
class UpdateNotificationSettingsEvent extends NotificationEvent {
  final bool? messagesEnabled;
  final bool? groupsEnabled;
  final bool? channelsEnabled;
  final bool? paymentsEnabled;
  final bool? mentionsEnabled;
  final bool? reactionsEnabled;
  final bool? soundEnabled;
  final bool? vibrationEnabled;

  const UpdateNotificationSettingsEvent({
    this.messagesEnabled,
    this.groupsEnabled,
    this.channelsEnabled,
    this.paymentsEnabled,
    this.mentionsEnabled,
    this.reactionsEnabled,
    this.soundEnabled,
    this.vibrationEnabled,
  });

  @override
  List<Object?> get props => [
        messagesEnabled,
        groupsEnabled,
        channelsEnabled,
        paymentsEnabled,
        mentionsEnabled,
        reactionsEnabled,
        soundEnabled,
        vibrationEnabled,
      ];
}

/// Event to get unread count
class GetUnreadCountEvent extends NotificationEvent {
  const GetUnreadCountEvent();
}

/// Event to mark notification as read
class MarkNotificationAsReadEvent extends NotificationEvent {
  final String notificationId;

  const MarkNotificationAsReadEvent(this.notificationId);

  @override
  List<Object?> get props => [notificationId];
}

/// Event to mark all notifications as read
class MarkAllNotificationsAsReadEvent extends NotificationEvent {
  const MarkAllNotificationsAsReadEvent();
}
