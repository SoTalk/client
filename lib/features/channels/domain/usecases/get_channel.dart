import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/channel.dart';
import '../repositories/channel_repository.dart';

@lazySingleton
class GetChannel {
  final ChannelRepository repository;

  GetChannel(this.repository);

  Future<Either<Failure, Channel>> byUsername(String username) {
    return repository.getChannelByUsername(username);
  }

  Future<Either<Failure, Channel>> byId(String channelId) {
    return repository.getChannelById(channelId);
  }
}
