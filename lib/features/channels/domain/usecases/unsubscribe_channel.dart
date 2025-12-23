import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/channel_repository.dart';

@lazySingleton
class UnsubscribeChannel {
  final ChannelRepository repository;

  UnsubscribeChannel(this.repository);

  Future<Either<Failure, void>> call(String channelId) {
    return repository.unsubscribe(channelId);
  }
}
