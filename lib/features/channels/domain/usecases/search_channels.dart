import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/channel.dart';
import '../repositories/channel_repository.dart';

@lazySingleton
class SearchChannels {
  final ChannelRepository repository;

  SearchChannels(this.repository);

  Future<Either<Failure, List<Channel>>> call(String query) {
    return repository.searchChannels(query);
  }
}
