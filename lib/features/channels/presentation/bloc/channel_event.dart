import 'package:equatable/equatable.dart';
import '../../domain/entities/channel_admin.dart';

abstract class ChannelEvent extends Equatable {
  const ChannelEvent();

  @override
  List<Object?> get props => [];
}

class LoadPublicChannels extends ChannelEvent {
  const LoadPublicChannels();
}

class LoadSubscribedChannels extends ChannelEvent {
  const LoadSubscribedChannels();
}

class CreateChannelEvent extends ChannelEvent {
  final String name;
  final String username;
  final String? description;
  final String? avatar;
  final bool isPublic;

  const CreateChannelEvent({
    required this.name,
    required this.username,
    this.description,
    this.avatar,
    this.isPublic = true,
  });

  @override
  List<Object?> get props => [name, username, description, avatar, isPublic];
}

class LoadChannelByUsername extends ChannelEvent {
  final String username;

  const LoadChannelByUsername(this.username);

  @override
  List<Object?> get props => [username];
}

class LoadChannelById extends ChannelEvent {
  final String channelId;

  const LoadChannelById(this.channelId);

  @override
  List<Object?> get props => [channelId];
}

class SubscribeToChannel extends ChannelEvent {
  final String channelId;

  const SubscribeToChannel(this.channelId);

  @override
  List<Object?> get props => [channelId];
}

class UnsubscribeFromChannel extends ChannelEvent {
  final String channelId;

  const UnsubscribeFromChannel(this.channelId);

  @override
  List<Object?> get props => [channelId];
}

class ToggleChannelNotifications extends ChannelEvent {
  final String channelId;
  final bool enabled;

  const ToggleChannelNotifications({
    required this.channelId,
    required this.enabled,
  });

  @override
  List<Object?> get props => [channelId, enabled];
}

class SearchChannelsEvent extends ChannelEvent {
  final String query;

  const SearchChannelsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class LoadChannelSubscribers extends ChannelEvent {
  final String channelId;

  const LoadChannelSubscribers(this.channelId);

  @override
  List<Object?> get props => [channelId];
}

class AddChannelAdmin extends ChannelEvent {
  final String channelId;
  final String userId;
  final List<AdminPermission> permissions;

  const AddChannelAdmin({
    required this.channelId,
    required this.userId,
    required this.permissions,
  });

  @override
  List<Object?> get props => [channelId, userId, permissions];
}

class DeleteChannelEvent extends ChannelEvent {
  final String channelId;

  const DeleteChannelEvent(this.channelId);

  @override
  List<Object?> get props => [channelId];
}
