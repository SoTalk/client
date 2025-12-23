import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/privacy_settings.dart';
import '../repositories/privacy_repository.dart';

@lazySingleton
class GetPrivacySettings {
  final PrivacyRepository repository;

  GetPrivacySettings(this.repository);

  Future<Either<Failure, PrivacySettings>> call() {
    return repository.getPrivacySettings();
  }
}
