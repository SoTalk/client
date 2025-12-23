// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'blocked_user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockedUserModel _$BlockedUserModelFromJson(Map<String, dynamic> json) =>
    BlockedUserModel(
      userId: json['user_id'] as String,
      blockedUserId: json['blocked_user_id'] as String,
      username: json['username'] as String,
      displayName: json['display_name'] as String?,
      avatar: json['avatar'] as String?,
      blockedAt: DateTime.parse(json['blocked_at'] as String),
    );

Map<String, dynamic> _$BlockedUserModelToJson(BlockedUserModel instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'blocked_user_id': instance.blockedUserId,
      'username': instance.username,
      'display_name': instance.displayName,
      'avatar': instance.avatar,
      'blocked_at': instance.blockedAt.toIso8601String(),
    };
