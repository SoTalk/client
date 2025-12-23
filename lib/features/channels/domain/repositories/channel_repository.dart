import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/channel.dart';
import '../entities/channel_admin.dart';
import '../entities/channel_subscriber.dart';

abstract class ChannelRepository {
  Future<Either<Failure, Channel>> createChannel({
    required String name,
    required String username,
    String? description,
    String? avatar,
    bool isPublic = true,
  });

  Future<Either<Failure, Channel>> getChannelByUsername(String username);

  Future<Either<Failure, Channel>> getChannelById(String channelId);

  Future<Either<Failure, Channel>> updateChannel({
    required String channelId,
    String? name,
    String? username,
    String? description,
    String? avatar,
    bool? isPublic,
  });

  Future<Either<Failure, void>> deleteChannel(String channelId);

  Future<Either<Failure, void>> subscribe(String channelId);

  Future<Either<Failure, void>> unsubscribe(String channelId);

  Future<Either<Failure, void>> toggleNotifications({
    required String channelId,
    required bool enabled,
  });

  Future<Either<Failure, List<ChannelSubscriber>>> getSubscribers(String channelId);

  Future<Either<Failure, void>> addAdmin({
    required String channelId,
    required String userId,
    required List<AdminPermission> permissions,
  });

  Future<Either<Failure, void>> removeAdmin({
    required String channelId,
    required String userId,
  });

  Future<Either<Failure, List<ChannelAdmin>>> getAdmins(String channelId);

  Future<Either<Failure, List<Channel>>> getPublicChannels();

  Future<Either<Failure, List<Channel>>> getSubscribedChannels();

  Future<Either<Failure, List<Channel>>> searchChannels(String query);
}
