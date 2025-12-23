import 'package:equatable/equatable.dart';

enum MemberRole {
  admin,
  moderator,
  member,
}

class GroupMember extends Equatable {
  final String groupId;
  final String userId;
  final String username;
  final String? displayName;
  final String? avatar;
  final MemberRole role;
  final Map<String, dynamic>? permissions;
  final DateTime joinedAt;

  const GroupMember({
    required this.groupId,
    required this.userId,
    required this.username,
    this.displayName,
    this.avatar,
    this.role = MemberRole.member,
    this.permissions,
    required this.joinedAt,
  });

  @override
  List<Object?> get props => [
        groupId,
        userId,
        username,
        displayName,
        avatar,
        role,
        permissions,
        joinedAt,
      ];

  GroupMember copyWith({
    String? groupId,
    String? userId,
    String? username,
    String? displayName,
    String? avatar,
    MemberRole? role,
    Map<String, dynamic>? permissions,
    DateTime? joinedAt,
  }) {
    return GroupMember(
      groupId: groupId ?? this.groupId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatar: avatar ?? this.avatar,
      role: role ?? this.role,
      permissions: permissions ?? this.permissions,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  // Check if member is admin
  bool get isAdmin => role == MemberRole.admin;

  // Check if member is moderator or admin
  bool get isModerator => role == MemberRole.moderator || role == MemberRole.admin;

  // Check if member can remove others
  bool get canRemoveMembers => isAdmin || isModerator;

  // Check if member can edit group
  bool get canEditGroup => isAdmin;
}
