import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/channel.dart';
import '../repositories/channel_repository.dart';

@lazySingleton
class CreateChannel {
  final ChannelRepository repository;

  CreateChannel(this.repository);

  Future<Either<Failure, Channel>> call({
    required String name,
    required String username,
    String? description,
    String? avatar,
    bool isPublic = true,
  }) {
    return repository.createChannel(
      name: name,
      username: username,
      description: description,
      avatar: avatar,
      isPublic: isPublic,
    );
  }
}
