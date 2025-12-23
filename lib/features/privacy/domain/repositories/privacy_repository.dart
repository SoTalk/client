import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/blocked_user.dart';
import '../entities/privacy_settings.dart';

abstract class PrivacyRepository {
  Future<Either<Failure, PrivacySettings>> getPrivacySettings();

  Future<Either<Failure, PrivacySettings>> updatePrivacySettings({
    Visibility? profilePhotoVisibility,
    Visibility? lastSeenVisibility,
    Visibility? statusVisibility,
    bool? readReceiptsEnabled,
    bool? typingIndicatorEnabled,
  });

  Future<Either<Failure, void>> blockUser(String userId);

  Future<Either<Failure, void>> unblockUser(String userId);

  Future<Either<Failure, List<BlockedUser>>> getBlockedUsers();

  Future<Either<Failure, bool>> isUserBlocked(String userId);
}
