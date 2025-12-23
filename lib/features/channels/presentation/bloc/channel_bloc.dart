import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/repositories/channel_repository.dart';
import '../../domain/usecases/create_channel.dart';
import '../../domain/usecases/get_channel.dart';
import '../../domain/usecases/search_channels.dart';
import '../../domain/usecases/subscribe_channel.dart';
import '../../domain/usecases/unsubscribe_channel.dart';
import 'channel_event.dart';
import 'channel_state.dart';

@injectable
class ChannelBloc extends Bloc<ChannelEvent, ChannelState> {
  final CreateChannel createChannel;
  final GetChannel getChannel;
  final SubscribeChannel subscribeChannel;
  final UnsubscribeChannel unsubscribeChannel;
  final SearchChannels searchChannels;
  final ChannelRepository repository;

  ChannelBloc({
    required this.createChannel,
    required this.getChannel,
    required this.subscribeChannel,
    required this.unsubscribeChannel,
    required this.searchChannels,
    required this.repository,
  }) : super(const ChannelInitial()) {
    on<LoadPublicChannels>(_onLoadPublicChannels);
    on<LoadSubscribedChannels>(_onLoadSubscribedChannels);
    on<CreateChannelEvent>(_onCreateChannel);
    on<LoadChannelByUsername>(_onLoadChannelByUsername);
    on<LoadChannelById>(_onLoadChannelById);
    on<SubscribeToChannel>(_onSubscribeToChannel);
    on<UnsubscribeFromChannel>(_onUnsubscribeFromChannel);
    on<ToggleChannelNotifications>(_onToggleNotifications);
    on<SearchChannelsEvent>(_onSearchChannels);
    on<LoadChannelSubscribers>(_onLoadChannelSubscribers);
    on<AddChannelAdmin>(_onAddChannelAdmin);
    on<DeleteChannelEvent>(_onDeleteChannel);
  }

  Future<void> _onLoadPublicChannels(
    LoadPublicChannels event,
    Emitter<ChannelState> emit,
  ) async {
    emit(const ChannelLoading());

    final result = await repository.getPublicChannels();
    result.fold(
      (failure) => emit(ChannelError(failure.message)),
      (channels) => emit(ChannelsLoaded(channels)),
    );
  }

  Future<void> _onLoadSubscribedChannels(
    LoadSubscribedChannels event,
    Emitter<ChannelState> emit,
  ) async {
    emit(const ChannelLoading());

    final result = await repository.getSubscribedChannels();
    result.fold(
      (failure) => emit(ChannelError(failure.message)),
      (channels) => emit(ChannelsLoaded(channels)),
    );
  }

  Future<void> _onCreateChannel(
    CreateChannelEvent event,
    Emitter<ChannelState> emit,
  ) async {
    emit(const ChannelLoading());

    final result = await createChannel(
      name: event.name,
      username: event.username,
      description: event.description,
      avatar: event.avatar,
      isPublic: event.isPublic,
    );

    result.fold(
      (failure) => emit(ChannelError(failure.message)),
      (channel) => emit(ChannelCreated(channel)),
    );
  }

  Future<void> _onLoadChannelByUsername(
    LoadChannelByUsername event,
    Emitter<ChannelState> emit,
  ) async {
    emit(const ChannelLoading());

    final channelResult = await getChannel.byUsername(event.username);

    channelResult.fold(
      (failure) => emit(ChannelError(failure.message)),
      (channel) async {
        final subscribersResult = await repository.getSubscribers(channel.id);
        subscribersResult.fold(
          (failure) => emit(ChannelError(failure.message)),
          (subscribers) => emit(ChannelDetailsLoaded(
            channel: channel,
            subscribers: subscribers,
          )),
        );
      },
    );
  }

  Future<void> _onLoadChannelById(
    LoadChannelById event,
    Emitter<ChannelState> emit,
  ) async {
    emit(const ChannelLoading());

    final channelResult = await getChannel.byId(event.channelId);

    channelResult.fold(
      (failure) => emit(ChannelError(failure.message)),
      (channel) async {
        final subscribersResult = await repository.getSubscribers(channel.id);
        subscribersResult.fold(
          (failure) => emit(ChannelError(failure.message)),
          (subscribers) => emit(ChannelDetailsLoaded(
            channel: channel,
            subscribers: subscribers,
          )),
        );
      },
    );
  }

  Future<void> _onSubscribeToChannel(
    SubscribeToChannel event,
    Emitter<ChannelState> emit,
  ) async {
    emit(const ChannelLoading());

    final result = await subscribeChannel(event.channelId);
    result.fold(
      (failure) => emit(ChannelError(failure.message)),
      (_) => emit(const ChannelSubscribed()),
    );
  }

  Future<void> _onUnsubscribeFromChannel(
    UnsubscribeFromChannel event,
    Emitter<ChannelState> emit,
  ) async {
    emit(const ChannelLoading());

    final result = await unsubscribeChannel(event.channelId);
    result.fold(
      (failure) => emit(ChannelError(failure.message)),
      (_) => emit(const ChannelUnsubscribed()),
    );
  }

  Future<void> _onToggleNotifications(
    ToggleChannelNotifications event,
    Emitter<ChannelState> emit,
  ) async {
    emit(const ChannelLoading());

    final result = await repository.toggleNotifications(
      channelId: event.channelId,
      enabled: event.enabled,
    );

    result.fold(
      (failure) => emit(ChannelError(failure.message)),
      (_) => emit(const ChannelNotificationsToggled()),
    );
  }

  Future<void> _onSearchChannels(
    SearchChannelsEvent event,
    Emitter<ChannelState> emit,
  ) async {
    if (event.query.trim().isEmpty) {
      emit(const ChannelSearchResults([]));
      return;
    }

    emit(const ChannelLoading());

    final result = await searchChannels(event.query);
    result.fold(
      (failure) => emit(ChannelError(failure.message)),
      (channels) => emit(ChannelSearchResults(channels)),
    );
  }

  Future<void> _onLoadChannelSubscribers(
    LoadChannelSubscribers event,
    Emitter<ChannelState> emit,
  ) async {
    emit(const ChannelLoading());

    final result = await repository.getSubscribers(event.channelId);
    result.fold(
      (failure) => emit(ChannelError(failure.message)),
      (subscribers) {
        // Reload full channel details
        add(LoadChannelById(event.channelId));
      },
    );
  }

  Future<void> _onAddChannelAdmin(
    AddChannelAdmin event,
    Emitter<ChannelState> emit,
  ) async {
    emit(const ChannelLoading());

    final result = await repository.addAdmin(
      channelId: event.channelId,
      userId: event.userId,
      permissions: event.permissions,
    );

    result.fold(
      (failure) => emit(ChannelError(failure.message)),
      (_) {
        // Reload channel details
        add(LoadChannelById(event.channelId));
      },
    );
  }

  Future<void> _onDeleteChannel(
    DeleteChannelEvent event,
    Emitter<ChannelState> emit,
  ) async {
    emit(const ChannelLoading());

    final result = await repository.deleteChannel(event.channelId);
    result.fold(
      (failure) => emit(ChannelError(failure.message)),
      (_) => emit(const ChannelDeleted()),
    );
  }
}
