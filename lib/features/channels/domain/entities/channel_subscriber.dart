import 'package:equatable/equatable.dart';

class ChannelSubscriber extends Equatable {
  final String channelId;
  final String userId;
  final String username;
  final String? displayName;
  final String? avatar;
  final bool notificationsEnabled;
  final DateTime subscribedAt;

  const ChannelSubscriber({
    required this.channelId,
    required this.userId,
    required this.username,
    this.displayName,
    this.avatar,
    this.notificationsEnabled = true,
    required this.subscribedAt,
  });

  @override
  List<Object?> get props => [
        channelId,
        userId,
        username,
        displayName,
        avatar,
        notificationsEnabled,
        subscribedAt,
      ];

  ChannelSubscriber copyWith({
    String? channelId,
    String? userId,
    String? username,
    String? displayName,
    String? avatar,
    bool? notificationsEnabled,
    DateTime? subscribedAt,
  }) {
    return ChannelSubscriber(
      channelId: channelId ?? this.channelId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatar: avatar ?? this.avatar,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      subscribedAt: subscribedAt ?? this.subscribedAt,
    );
  }
}
