import 'package:equatable/equatable.dart';

class BlockedUser extends Equatable {
  final String userId;
  final String blockedUserId;
  final String username;
  final String? displayName;
  final String? avatar;
  final DateTime blockedAt;

  const BlockedUser({
    required this.userId,
    required this.blockedUserId,
    required this.username,
    this.displayName,
    this.avatar,
    required this.blockedAt,
  });

  @override
  List<Object?> get props => [
        userId,
        blockedUserId,
        username,
        displayName,
        avatar,
        blockedAt,
      ];

  BlockedUser copyWith({
    String? userId,
    String? blockedUserId,
    String? username,
    String? displayName,
    String? avatar,
    DateTime? blockedAt,
  }) {
    return BlockedUser(
      userId: userId ?? this.userId,
      blockedUserId: blockedUserId ?? this.blockedUserId,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatar: avatar ?? this.avatar,
      blockedAt: blockedAt ?? this.blockedAt,
    );
  }
}
