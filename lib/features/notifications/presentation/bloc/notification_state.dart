import 'package:equatable/equatable.dart';

import '../../domain/entities/notification_settings.dart';

/// Base class for all notification states
abstract class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class NotificationInitial extends NotificationState {
  const NotificationInitial();
}

/// Settings loading state
class NotificationSettingsLoading extends NotificationState {
  const NotificationSettingsLoading();
}

/// Settings loaded successfully
class NotificationSettingsLoaded extends NotificationState {
  final NotificationSettings settings;

  const NotificationSettingsLoaded(this.settings);

  @override
  List<Object?> get props => [settings];
}

/// Settings updating state
class NotificationSettingsUpdating extends NotificationState {
  const NotificationSettingsUpdating();
}

/// Settings updated successfully
class NotificationSettingsUpdated extends NotificationState {
  final NotificationSettings settings;
  final String message;

  const NotificationSettingsUpdated(
    this.settings, {
    this.message = 'Settings updated successfully',
  });

  @override
  List<Object?> get props => [settings, message];
}

/// Unread count loaded
class UnreadCountLoaded extends NotificationState {
  final int count;

  const UnreadCountLoaded(this.count);

  @override
  List<Object?> get props => [count];
}

/// Notification marked as read
class NotificationMarkedAsRead extends NotificationState {
  const NotificationMarkedAsRead();
}

/// All notifications marked as read
class AllNotificationsMarkedAsRead extends NotificationState {
  const AllNotificationsMarkedAsRead();
}

/// Error state
class NotificationError extends NotificationState {
  final String message;

  const NotificationError(this.message);

  @override
  List<Object?> get props => [message];
}
