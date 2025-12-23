import 'package:equatable/equatable.dart';

enum AdminPermission {
  postMessages,
  deleteMessages,
  pinMessages,
  manageSubscribers,
  editChannelInfo,
}

class ChannelAdmin extends Equatable {
  final String channelId;
  final String userId;
  final String username;
  final String? displayName;
  final String? avatar;
  final List<AdminPermission> permissions;
  final DateTime addedAt;

  const ChannelAdmin({
    required this.channelId,
    required this.userId,
    required this.username,
    this.displayName,
    this.avatar,
    this.permissions = const [],
    required this.addedAt,
  });

  @override
  List<Object?> get props => [
        channelId,
        userId,
        username,
        displayName,
        avatar,
        permissions,
        addedAt,
      ];

  ChannelAdmin copyWith({
    String? channelId,
    String? userId,
    String? username,
    String? displayName,
    String? avatar,
    List<AdminPermission>? permissions,
    DateTime? addedAt,
  }) {
    return ChannelAdmin(
      channelId: channelId ?? this.channelId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatar: avatar ?? this.avatar,
      permissions: permissions ?? this.permissions,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  // Check if admin has specific permission
  bool hasPermission(AdminPermission permission) {
    return permissions.contains(permission);
  }

  // Check if admin can post
  bool get canPost => hasPermission(AdminPermission.postMessages);

  // Check if admin can manage subscribers
  bool get canManageSubscribers => hasPermission(AdminPermission.manageSubscribers);
}
