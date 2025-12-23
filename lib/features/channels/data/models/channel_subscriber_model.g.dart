// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_subscriber_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChannelSubscriberModel _$ChannelSubscriberModelFromJson(
  Map<String, dynamic> json,
) => ChannelSubscriberModel(
  channelId: json['channel_id'] as String,
  userId: json['user_id'] as String,
  username: json['username'] as String,
  displayName: json['display_name'] as String?,
  avatar: json['avatar'] as String?,
  notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
  subscribedAt: DateTime.parse(json['subscribed_at'] as String),
);

Map<String, dynamic> _$ChannelSubscriberModelToJson(
  ChannelSubscriberModel instance,
) => <String, dynamic>{
  'channel_id': instance.channelId,
  'user_id': instance.userId,
  'username': instance.username,
  'display_name': instance.displayName,
  'avatar': instance.avatar,
  'notifications_enabled': instance.notificationsEnabled,
  'subscribed_at': instance.subscribedAt.toIso8601String(),
};
