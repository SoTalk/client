import 'package:equatable/equatable.dart';

/// User presence status
enum UserPresenceStatus {
  online,
  offline,
  away;

  static UserPresenceStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'online':
        return UserPresenceStatus.online;
      case 'offline':
        return UserPresenceStatus.offline;
      case 'away':
        return UserPresenceStatus.away;
      default:
        return UserPresenceStatus.offline;
    }
  }

  String get value {
    switch (this) {
      case UserPresenceStatus.online:
        return 'online';
      case UserPresenceStatus.offline:
        return 'offline';
      case UserPresenceStatus.away:
        return 'away';
    }
  }
}

/// User presence info
class UserPresence {
  final String userId;
  final UserPresenceStatus status;
  final DateTime? lastSeen;

  const UserPresence({
    required this.userId,
    required this.status,
    this.lastSeen,
  });

  UserPresence copyWith({
    String? userId,
    UserPresenceStatus? status,
    DateTime? lastSeen,
  }) {
    return UserPresence(
      userId: userId ?? this.userId,
      status: status ?? this.status,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }
}

/// Presence state
abstract class PresenceState extends Equatable {
  const PresenceState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class PresenceInitial extends PresenceState {
  const PresenceInitial();
}

/// Presence loaded with user statuses
class PresenceLoaded extends PresenceState {
  final Map<String, UserPresence> userPresences;

  const PresenceLoaded({
    required this.userPresences,
  });

  @override
  List<Object?> get props => [userPresences];

  /// Get presence for a specific user
  UserPresence? getUserPresence(String userId) {
    return userPresences[userId];
  }

  /// Check if user is online
  bool isUserOnline(String userId) {
    final presence = userPresences[userId];
    return presence?.status == UserPresenceStatus.online;
  }

  /// Get last seen for user
  DateTime? getLastSeen(String userId) {
    return userPresences[userId]?.lastSeen;
  }

  /// Create a copy with updated presence
  PresenceLoaded copyWith({
    Map<String, UserPresence>? userPresences,
  }) {
    return PresenceLoaded(
      userPresences: userPresences ?? this.userPresences,
    );
  }
}
