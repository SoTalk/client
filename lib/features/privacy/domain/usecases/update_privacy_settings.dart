import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/privacy_settings.dart';
import '../repositories/privacy_repository.dart';

@lazySingleton
class UpdatePrivacySettings {
  final PrivacyRepository repository;

  UpdatePrivacySettings(this.repository);

  Future<Either<Failure, PrivacySettings>> call({
    Visibility? profilePhotoVisibility,
    Visibility? lastSeenVisibility,
    Visibility? statusVisibility,
    bool? readReceiptsEnabled,
    bool? typingIndicatorEnabled,
  }) {
    return repository.updatePrivacySettings(
      profilePhotoVisibility: profilePhotoVisibility,
      lastSeenVisibility: lastSeenVisibility,
      statusVisibility: statusVisibility,
      readReceiptsEnabled: readReceiptsEnabled,
      typingIndicatorEnabled: typingIndicatorEnabled,
    );
  }
}
