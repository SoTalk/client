import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/channel_subscriber.dart';

part 'channel_subscriber_model.g.dart';

/// Channel subscriber data model for API responses
@JsonSerializable()
class ChannelSubscriberModel {
  @JsonKey(name: 'channel_id')
  final String channelId;
  @JsonKey(name: 'user_id')
  final String userId;
  final String username;
  @JsonKey(name: 'display_name')
  final String? displayName;
  final String? avatar;
  @JsonKey(name: 'notifications_enabled')
  final bool notificationsEnabled;
  @JsonKey(name: 'subscribed_at')
  final DateTime subscribedAt;

  ChannelSubscriberModel({
    required this.channelId,
    required this.userId,
    required this.username,
    this.displayName,
    this.avatar,
    this.notificationsEnabled = true,
    required this.subscribedAt,
  });

  factory ChannelSubscriberModel.fromJson(Map<String, dynamic> json) =>
      _$ChannelSubscriberModelFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelSubscriberModelToJson(this);

  ChannelSubscriber toEntity() {
    return ChannelSubscriber(
      channelId: channelId,
      userId: userId,
      username: username,
      displayName: displayName,
      avatar: avatar,
      notificationsEnabled: notificationsEnabled,
      subscribedAt: subscribedAt,
    );
  }

  factory ChannelSubscriberModel.fromEntity(ChannelSubscriber subscriber) {
    return ChannelSubscriberModel(
      channelId: subscriber.channelId,
      userId: subscriber.userId,
      username: subscriber.username,
      displayName: subscriber.displayName,
      avatar: subscriber.avatar,
      notificationsEnabled: subscriber.notificationsEnabled,
      subscribedAt: subscriber.subscribedAt,
    );
  }
}
