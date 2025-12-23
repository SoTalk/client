import 'package:equatable/equatable.dart';
import '../../domain/entities/channel.dart';
import '../../domain/entities/channel_subscriber.dart';

abstract class ChannelState extends Equatable {
  const ChannelState();

  @override
  List<Object?> get props => [];
}

class ChannelInitial extends ChannelState {
  const ChannelInitial();
}

class ChannelLoading extends ChannelState {
  const ChannelLoading();
}

class ChannelsLoaded extends ChannelState {
  final List<Channel> channels;

  const ChannelsLoaded(this.channels);

  @override
  List<Object?> get props => [channels];
}

class ChannelDetailsLoaded extends ChannelState {
  final Channel channel;
  final List<ChannelSubscriber> subscribers;

  const ChannelDetailsLoaded({
    required this.channel,
    required this.subscribers,
  });

  @override
  List<Object?> get props => [channel, subscribers];
}

class ChannelCreated extends ChannelState {
  final Channel channel;

  const ChannelCreated(this.channel);

  @override
  List<Object?> get props => [channel];
}

class ChannelSubscribed extends ChannelState {
  const ChannelSubscribed();
}

class ChannelUnsubscribed extends ChannelState {
  const ChannelUnsubscribed();
}

class ChannelNotificationsToggled extends ChannelState {
  const ChannelNotificationsToggled();
}

class ChannelSearchResults extends ChannelState {
  final List<Channel> results;

  const ChannelSearchResults(this.results);

  @override
  List<Object?> get props => [results];
}

class ChannelDeleted extends ChannelState {
  const ChannelDeleted();
}

class ChannelError extends ChannelState {
  final String message;

  const ChannelError(this.message);

  @override
  List<Object?> get props => [message];
}
