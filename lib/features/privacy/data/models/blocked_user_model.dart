import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/blocked_user.dart';

part 'blocked_user_model.g.dart';

/// Blocked user data model for API responses
@JsonSerializable()
class BlockedUserModel {
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'blocked_user_id')
  final String blockedUserId;
  final String username;
  @JsonKey(name: 'display_name')
  final String? displayName;
  final String? avatar;
  @JsonKey(name: 'blocked_at')
  final DateTime blockedAt;

  BlockedUserModel({
    required this.userId,
    required this.blockedUserId,
    required this.username,
    this.displayName,
    this.avatar,
    required this.blockedAt,
  });

  factory BlockedUserModel.fromJson(Map<String, dynamic> json) =>
      _$BlockedUserModelFromJson(json);

  Map<String, dynamic> toJson() => _$BlockedUserModelToJson(this);

  BlockedUser toEntity() {
    return BlockedUser(
      userId: userId,
      blockedUserId: blockedUserId,
      username: username,
      displayName: displayName,
      avatar: avatar,
      blockedAt: blockedAt,
    );
  }

  factory BlockedUserModel.fromEntity(BlockedUser user) {
    return BlockedUserModel(
      userId: user.userId,
      blockedUserId: user.blockedUserId,
      username: user.username,
      displayName: user.displayName,
      avatar: user.avatar,
      blockedAt: user.blockedAt,
    );
  }
}
