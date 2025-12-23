import 'package:equatable/equatable.dart';

/// Presence events
abstract class PresenceEvent extends Equatable {
  const PresenceEvent();

  @override
  List<Object?> get props => [];
}

/// User went online
class UserOnlineEvent extends PresenceEvent {
  final String userId;
  final DateTime timestamp;

  const UserOnlineEvent({
    required this.userId,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [userId, timestamp];
}

/// User went offline
class UserOfflineEvent extends PresenceEvent {
  final String userId;
  final DateTime timestamp;

  const UserOfflineEvent({
    required this.userId,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [userId, timestamp];
}

/// User went away
class UserAwayEvent extends PresenceEvent {
  final String userId;
  final DateTime timestamp;

  const UserAwayEvent({
    required this.userId,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [userId, timestamp];
}

/// Get user presence status
class GetUserPresenceEvent extends PresenceEvent {
  final String userId;

  const GetUserPresenceEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}
