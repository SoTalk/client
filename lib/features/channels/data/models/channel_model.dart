import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/channel.dart';

part 'channel_model.g.dart';

/// Channel data model for API responses
@JsonSerializable()
class ChannelModel {
  final String id;
  @JsonKey(name: 'conversation_id')
  final String conversationId;
  final String name;
  final String username;
  final String? description;
  final String? avatar;
  @JsonKey(name: 'owner_id')
  final String ownerId;
  @JsonKey(name: 'is_public')
  final bool isPublic;
  @JsonKey(name: 'subscriber_count')
  final int subscriberCount;
  final Map<String, dynamic>? settings;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  ChannelModel({
    required this.id,
    required this.conversationId,
    required this.name,
    required this.username,
    this.description,
    this.avatar,
    required this.ownerId,
    this.isPublic = true,
    this.subscriberCount = 0,
    this.settings,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChannelModel.fromJson(Map<String, dynamic> json) =>
      _$ChannelModelFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelModelToJson(this);

  Channel toEntity() {
    return Channel(
      id: id,
      conversationId: conversationId,
      name: name,
      username: username,
      description: description,
      avatar: avatar,
      ownerId: ownerId,
      isPublic: isPublic,
      subscriberCount: subscriberCount,
      settings: settings,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory ChannelModel.fromEntity(Channel channel) {
    return ChannelModel(
      id: channel.id,
      conversationId: channel.conversationId,
      name: channel.name,
      username: channel.username,
      description: channel.description,
      avatar: channel.avatar,
      ownerId: channel.ownerId,
      isPublic: channel.isPublic,
      subscriberCount: channel.subscriberCount,
      settings: channel.settings,
      createdAt: channel.createdAt,
      updatedAt: channel.updatedAt,
    );
  }
}
